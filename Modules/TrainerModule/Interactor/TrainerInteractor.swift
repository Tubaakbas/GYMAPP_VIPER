import Foundation
import FirebaseAuth
import FirebaseFirestore

class TrainerInteractor: AnyTrainerInteractor {
    weak var output: TrainerInteractorOutput?
    private let db = Firestore.firestore()
    
    private var currentStudentFetchID: UUID?
    private var classesListener: ListenerRegistration?
    
    deinit {
        classesListener?.remove()
        print("DEBUG: TrainerInteractor Silindi, Dinleyiciler Kapatıldı.")
    }
    
    func loadClassesFromFirebase() {
        guard let uid = Auth.auth().currentUser?.uid else {
            Task { @MainActor in self.output?.onError(message: "Oturum bulunamadı.") }
            return
        }
        
        classesListener?.remove()
        
        classesListener = db.collection("classes")
            .whereField("instructorId", isEqualTo: uid)
            .order(by: "date", descending: false)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                
                Task { @MainActor in
                    if let error = error {
                        self.output?.onError(message: error.localizedDescription)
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
    
    func signOut() {
        do {
            try AuthManager.shared.logout()
        } catch {
            Task { @MainActor in self.output?.onError(message: "Çıkış hatası: \(error.localizedDescription)") }
        }
    }
    
    // 🌟 TEMİZLENDİ: Task ve async/await yapısı sadeleştirildi
    func saveClassToFirebase(title: String, date: Date, capacity: Int) {
        // 1. KURAL: Geçmiş tarihe ders açılamaz! (Business Logic)
        if date < Date() {
            Task { @MainActor in self.output?.onError(message: "Geçmiş bir tarihe ders ekleyemezsiniz!") }
            return
        }
        
        guard let user = Auth.auth().currentUser else {
            Task { @MainActor in self.output?.onError(message: "Oturum hatası!") }
            return
        }
        
        Task {
            do {
                // 1. Eğitmen bilgilerini al
                let snapshot = try await db.collection("users").document(user.uid).getDocument()
                let appUser = try? snapshot.data(as: AppUser.self)
                let trainerName = appUser?.fullName ?? "Eğitmen"
                
                let newClass = GymClass(
                    id: nil,
                    title: title,
                    instructorId: user.uid,
                    instructorName: trainerName,
                    date: date,
                    duration: 60,
                    capacity: capacity,
                    enrolledStudents: []
                )
                
                // 2. Dersi kaydet
                _ = try db.collection("classes").addDocument(from: newClass)
                
                // UI'ı güncelle
                await MainActor.run { self.output?.didAddClassSuccessfully() }
                
            } catch {
                await MainActor.run { self.output?.onError(message: "Ders kaydedilirken hata oluştu: \(error.localizedDescription)") }
            }
        }
    }
    
    // 🌟 TEMİZLENDİ: Gereksiz Task sarmalları silindi
    func loadStudentsFromFirebase(studentIds: [String]) {
        let fetchID = UUID()
        self.currentStudentFetchID = fetchID
        
        guard !studentIds.isEmpty else {
            Task { @MainActor in self.output?.didFetchStudents([]) }
            return
        }
        
        Task {
            do {
                let snapshot = try await db.collection("users")
                    .whereField(FieldPath.documentID(), in: studentIds)
                    .getDocuments()
                
                // Yarış (Race Condition) kontrolü
                guard self.currentStudentFetchID == fetchID else { return }
                
                let students = snapshot.documents.compactMap { doc -> AppUser? in
                    var student = try? doc.data(as: AppUser.self)
                    student?.id = doc.documentID
                    return student
                }
                
                await MainActor.run { self.output?.didFetchStudents(students) }
                
            } catch {
                await MainActor.run { self.output?.onError(message: error.localizedDescription) }
            }
        }
    }
    
    //
    func deleteClassFromFirebase(id: String) {
        Task {
            do {
                try await db.collection("classes").document(id).delete()
                await MainActor.run { self.output?.didDeleteClassSuccessfully(id: id) }
            } catch {
                await MainActor.run { self.output?.onError(message: error.localizedDescription) }
            }
        }
    }
}
