import Foundation
import FirebaseAuth
import FirebaseFirestore

class AuthInteractor: AnyAuthInteractor {
    
    weak var output: AuthInteractorOutput?
    private let db = Firestore.firestore()
    
    func signInWithFirebase(email: String, password: String) {
        // 🌟 YENİ STANDART: Task ve async/await kullanımı
        Task {
            do {
                // 1. Firebase Auth Girişi
                let authResult = try await Auth.auth().signIn(withEmail: email, password: password)
                let uid = authResult.user.uid
                
                // 2. Firestore Veri Çekimi
                let document = try await db.collection("users").document(uid).getDocument()
                
                guard document.exists else {
                    await MainActor.run { output?.onError(message: "Kullanıcı Kaydı Bulunamadı.") }
                    return
                }
                
                // 3. Model Çevirimi
                var user = try document.data(as: AppUser.self)
                user.id = document.documentID
                
                // Başarılı sonucu Presenter'a ilet
                await MainActor.run { output?.didLoginSuccessfully(user: user) }
                
            } catch {
                // Hataları Presenter'a ilet
                await MainActor.run { output?.onError(message: "İşlem Başarısız: \(error.localizedDescription)") }
            }
        }
    }
}
