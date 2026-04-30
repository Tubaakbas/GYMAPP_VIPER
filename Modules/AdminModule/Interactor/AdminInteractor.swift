import Foundation
import FirebaseFirestore
import FirebaseCore
import FirebaseAuth

class AdminInteractor: AnyAdminInteractor {
    
    weak var output: AdminInteractorOutput?
    private let db = Firestore.firestore()
    
    private var studentsListener: ListenerRegistration?
    private var trainersListener: ListenerRegistration?
    
    deinit {
        studentsListener?.remove()
        trainersListener?.remove()
    }
    
    func signOut() {
        do {
            try AuthManager.shared.logout()
        } catch {
            Task { @MainActor in self.output?.showToastMessage("Çıkış hatası: \(error.localizedDescription)") }
        }
    }
    
    func fetchUsers() {
        studentsListener?.remove()
        trainersListener?.remove()
        
        studentsListener = db.collection("users").whereField("role.student", isNotEqualTo: NSNull()).addSnapshotListener { [weak self] snapshot, error in
            Task { @MainActor in
                guard let self = self else { return }
                if let error = error {
                    self.output?.showToastMessage("Hata: \(error.localizedDescription)")
                    return
                }
                let students = snapshot?.documents.compactMap { try? $0.data(as: AppUser.self) } ?? []
                self.output?.didFetchStudents(students)
            }
        }
        
        trainersListener = db.collection("users").whereField("role.trainer", isNotEqualTo: NSNull()).addSnapshotListener { [weak self] snapshot, error in
            Task { @MainActor in
                guard let self = self else { return }
                if let error = error {
                    self.output?.showToastMessage("Hata: \(error.localizedDescription)")
                    return
                }
                let trainers = snapshot?.documents.compactMap { try? $0.data(as: AppUser.self) } ?? []
                self.output?.didFetchTrainers(trainers)
            }
        }
    }
    
    func deleteUser(userId: String, role: UserRole) {
        Task {
            do {
                try await db.collection("users").document(userId).delete()
                
                if case .student = role {
                    let snapshot = try await db.collection("classes").whereField("enrolledStudents", arrayContains: userId).getDocuments()
                    for doc in snapshot.documents {
                        try await doc.reference.updateData([
                            "enrolledStudents": FieldValue.arrayRemove([userId])
                        ])
                    }
                } else if case .trainer = role {
                    let snapshot = try await db.collection("classes").whereField("instructorId", isEqualTo: userId).getDocuments()
                    for doc in snapshot.documents {
                        try await doc.reference.delete()
                    }
                }
                
                await MainActor.run { self.output?.didDeleteUserSuccess(userId: userId, role: role) }
                
            } catch {
                await MainActor.run { self.output?.showToastMessage("Hata: \(error.localizedDescription)") }
            }
        }
    }
    
    func saveStudentToFirebase(fullName: String, email: String, phone: String, gender: String, birthDate: Date, subscriptionEndDate: Date) {
        let role = UserRole.student(StudentDetails(paymentStatus: false, subscriptionEndDate: subscriptionEndDate))
        addUser(fullName: fullName, email: email, phone: phone, gender: gender, birthDate: birthDate, role: role)
    }
    
    func saveTrainerToFirebase(fullName: String, email: String, phone: String, gender: String, birthDate: Date, branch: String) {
        let role = UserRole.trainer(TrainerDetails(branch: branch))
        addUser(fullName: fullName, email: email, phone: phone, gender: gender, birthDate: birthDate, role: role)
    }
    
    func updateSubscriptionDate(userId: String, newDate: Date) {
        Task {
            do {
                try await db.collection("users").document(userId).updateData([
                    "role.student.subscriptionEndDate": Timestamp(date: newDate)
                ])
                await MainActor.run { self.output?.showToastMessage("✅ Tarih Güncellendi!") }
            } catch {
                await MainActor.run { self.output?.showToastMessage("❌ Hata: \(error.localizedDescription)") }
            }
        }
    }
    
    
    private func addUser(fullName: String, email: String, phone: String, gender: String, birthDate: Date, role: UserRole) {
        Task { @MainActor in self.output?.setLoadingState(true) }
        
        guard let apiKey = FirebaseApp.app()?.options.apiKey,
              let url = URL(string: "https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=\(apiKey)") else {
            Task { @MainActor in
                self.output?.setLoadingState(false)
                self.output?.showToastMessage("API Key veya URL hatalı.")
            }
            return
        }
        
        let body: [String: Any] = ["email": email, "password": "123456", "returnSecureToken": false]
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        Task {
            do {
                let (data, _) = try await URLSession.shared.data(for: request)
                guard let jsonObject = try JSONSerialization.jsonObject(with: data) as? [String: Any] else { throw URLError(.cannotDecodeRawData) }
                
                if let errorDict = jsonObject["error"] as? [String: Any], let message = errorDict["message"] as? String {
                    await MainActor.run {
                        self.output?.setLoadingState(false)
                        self.output?.showToastMessage("Kayıt Hatası: \(message)")
                    }
                    return
                }
                
                guard let uid = jsonObject["localId"] as? String else { throw URLError(.badServerResponse) }
                let newUser = AppUser(id: uid, email: email, fullName: fullName, role: role, phoneNumber: phone, gender: gender, birthDate: birthDate)
                
                try self.db.collection("users").document(uid).setData(from: newUser)
                
                await MainActor.run {
                    self.output?.setLoadingState(false)
                    let roleName = (newUser.studentDetails != nil) ? "Öğrenci" : "Eğitmen"
                    self.output?.showToastMessage("✅ \(roleName) Başarıyla Eklendi!")
                }
            } catch {
                await MainActor.run {
                    self.output?.setLoadingState(false)
                    self.output?.showToastMessage("❌ Veri Hatası: \(error.localizedDescription)")
                }
            }
        }
    }
    
    // =============================================
    // MARK: - STRESS TEST LOGIC
    // =============================================
    
    func prepareStressTestData(currentTrainers: [AppUser]) {
        // 1. Firebase dinleyicisini sustur (Gerçek veriyle çakışmasın)
        trainersListener?.remove()
        
        guard !currentTrainers.isEmpty else {
            Task { @MainActor in self.output?.showToastMessage("Test için en az 1 eğitmen olmalı!") }
            return
        }
        
        var expandedList: [AppUser] = []
        
        // 2. 1000 Eğitmen olana kadar kopyala
        while expandedList.count < 1000 {
            for trainer in currentTrainers {
                if expandedList.count >= 1000 { break }
                
                var duplicatedTrainer = trainer
                duplicatedTrainer.id = UUID().uuidString // Eşsiz ID
                expandedList.append(duplicatedTrainer)
            }
        }
        
        // 3. 1000 verilik yeni listeyi Presenter'a gönder
        Task { @MainActor in
            self.output?.didPrepareStressData(expandedList)
            self.output?.showToastMessage("1000 Eğitmen Test İçin Hazır!")
        }
    }
    
    func restoreAfterStressTest() {
        // Sistemi ilk haline döndür (Firebase'i tekrar dinlemeye başla)
        self.fetchUsers()
        Task { @MainActor in self.output?.showToastMessage("Test Bitti. Gerçek Verilere Dönüldü.") }
    }
}
