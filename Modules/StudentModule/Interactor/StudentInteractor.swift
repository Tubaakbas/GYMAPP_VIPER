import Foundation
import FirebaseAuth
import FirebaseFirestore

class StudentInteractor: AnyStudentInteractor {
    
    weak var output: StudentInteractorOutput?
    private let db = Firestore.firestore()
    
    private var userListener: ListenerRegistration?
    private var classesListener: ListenerRegistration?
    
    deinit {
        userListener?.remove()
        classesListener?.remove()
        print("DEBUG: StudentInteractor Silindi, Dinleyiciler Kapatıldı.")
    }
    
    
    
    // MARK: - Data Fetching (Gerçek zamanlı olduğu için SnapshotListener kalıyor, ancak içi temizlendi)
    func fetchCurrentUser() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        userListener?.remove()
        
        userListener = db.collection("users").document(uid).addSnapshotListener { [weak self] snapshot, error in
            guard let self = self else { return }
            
            Task { @MainActor in
                if let error = error {
                    self.output?.onError(message: "Kullanıcı bilgisi çekilemedi: \(error.localizedDescription)")
                    return
                }
                
                var user = try? snapshot?.data(as: AppUser.self)
                user?.id = snapshot?.documentID
                
                if let user = user {
                    self.output?.didFetchCurrentUser(user)
                }
            }
        }
    }
    
    func fetchAvailableClasses() {
        let startOfToday = Calendar.current.startOfDay(for: Date())
        classesListener?.remove()
        
        classesListener = db.collection("classes")
            .whereField("date", isGreaterThanOrEqualTo: startOfToday)
            .order(by: "date", descending: false)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                
                Task { @MainActor in
                    if let error = error {
                        self.output?.onError(message: "Dersler çekilemedi: \(error.localizedDescription)")
                        return
                    }
                    
                    let classes = snapshot?.documents.compactMap { doc -> GymClass? in
                        var gymClass = try? doc.data(as: GymClass.self)
                        gymClass?.id = doc.documentID
                        return gymClass
                    } ?? []
                    
                    self.output?.didFetchClasses(classes)
                }
            }
    }
    
    // MARK: - Auth İşlemleri
    func signOut() {
        do {
            try AuthManager.shared.logout()
        } catch {
            Task { @MainActor in self.output?.onError(message: "Çıkış hatası: \(error.localizedDescription)") }
        }
    }
    
    
    func checkTimeConflict(with targetClass: GymClass, userId: String, allClasses: [GymClass]) -> Bool {
        let startNew = targetClass.date
        let endNew = startNew.addingTimeInterval(TimeInterval(targetClass.duration * 60))
        
        return allClasses.contains { enrolledClass in
            if enrolledClass.enrolledStudents.contains(userId) && enrolledClass.id != targetClass.id {
                let startOld = enrolledClass.date
                let endOld = startOld.addingTimeInterval(TimeInterval(enrolledClass.duration * 60))
                return (startOld < endNew) && (startNew < endOld)
            }
            return false
        }
    }
    
    // MARK: - İş Mantığı (Business Logic)
    
    // Çakışma mantığı tamamen Interactor'a alındı
    private func hasTimeConflict(with targetClass: GymClass, userId: String, allClasses: [GymClass]) -> Bool {
        let startNew = targetClass.date
        let endNew = startNew.addingTimeInterval(TimeInterval(targetClass.duration * 60))
        
        return allClasses.contains { enrolledClass in
            if enrolledClass.enrolledStudents.contains(userId) && enrolledClass.id != targetClass.id {
                let startOld = enrolledClass.date
                let endOld = startOld.addingTimeInterval(TimeInterval(enrolledClass.duration * 60))
                return (startOld < endNew) && (startNew < endOld)
            }
            return false
        }
    }
    
    func joinClass(targetClass: GymClass, user: AppUser, allClasses: [GymClass]) {
        guard let userId = user.id, let classId = targetClass.id else { return }
        
        // 1. Kullanıcı gerçekten öğrenci mi?
        guard let studentDetails = user.studentDetails else {
            Task { @MainActor in self.output?.showToastMessage("❌ Yetki Hatası: Sadece öğrenciler kayıt olabilir.", isSuccess: false) }
            return
        }
        
        // 2. Ödemesi yapılmış mı?
        if !studentDetails.paymentStatus {
            Task { @MainActor in self.output?.showToastMessage("💳 Ödeme Bekliyor: Derse katılmak için ödeme yapın.", isSuccess: false) }
            return
        }
        
        // 3. TARİH KONTROLÜ
        guard let subDate = studentDetails.subscriptionEndDate, targetClass.date <= subDate else {
            Task { @MainActor in self.output?.showToastMessage("❌ Aboneliğiniz bu dersten önce bitiyor veya geçersiz!", isSuccess: false) }
            return
        }
        
        // 4. Zaman (Geçmiş Ders) Kontrolü
        let endTime = targetClass.date.addingTimeInterval(TimeInterval(targetClass.duration * 60))
        if endTime < Date() {
            Task { @MainActor in self.output?.showToastMessage("❌ Bu dersin süresi dolmuş, katılamazsınız!", isSuccess: false) }
            return
        }
        
        // 5. Çakışma Kontrolü (Artık kendi içinde çağırıyor)
        if hasTimeConflict(with: targetClass, userId: userId, allClasses: allClasses) {
            Task { @MainActor in self.output?.showToastMessage("❌ Başka bir dersinizle saatleri çakışıyor!", isSuccess: false) }
            return
        }
        
        // 6. Kontenjan Kontrolü
        if targetClass.enrolledStudents.count >= targetClass.capacity {
            Task { @MainActor in self.output?.showToastMessage("❌ Üzgünüz, ders kontenjanı dolu.", isSuccess: false) }
            return
        }
        
        // 7. Tekrarlı Kayıt Kontrolü
        if targetClass.enrolledStudents.contains(userId) {
            Task { @MainActor in self.output?.showToastMessage("⚠️ Zaten bu derse kayıtlısınız.", isSuccess: false) }
            return
        }
        
        // Tümü Başarılıysa Firebase'e Yaz! (async/await ile)
        Task {
            do {
                try await db.collection("classes").document(classId).updateData([
                    "enrolledStudents": FieldValue.arrayUnion([userId])
                ])
                Task { @MainActor in self.output?.showToastMessage("✅ Derse Katıldınız!", isSuccess: true) }
            } catch {
                Task { @MainActor in self.output?.showToastMessage("Hata: \(error.localizedDescription)", isSuccess: false) }
            }
        }
    }
    
    func leaveClass(classId: String, userId: String) {
        Task {
            do {
                try await db.collection("classes").document(classId).updateData([
                    "enrolledStudents": FieldValue.arrayRemove([userId])
                ])
                Task { @MainActor in self.output?.showToastMessage("🗑️ Dersten Ayrıldınız", isSuccess: false) }
            } catch {
                Task { @MainActor in self.output?.showToastMessage("Hata: \(error.localizedDescription)", isSuccess: false) }
            }
        }
    }
    
    func updatePaymentStatus(userId: String) {
        Task {
            do {
                try await db.collection("users").document(userId).updateData([
                    "role.student.paymentStatus": true
                ])
                Task { @MainActor in
                    self.output?.setLoadingState(false)
                    self.output?.showToastMessage("✅ Ödeme Başarılı!", isSuccess: true)
                }
            } catch {
                Task { @MainActor in
                    self.output?.setLoadingState(false)
                    self.output?.showToastMessage("❌ Ödeme Hatası: \(error.localizedDescription)", isSuccess: false)
                }
            }
        }
    }
}
