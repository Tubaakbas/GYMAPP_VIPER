import Foundation
import FirebaseAuth

class AuthManager {
    static let shared = AuthManager()
    
    private init() {}
    
    // "throws" ekledik ki hata olursa Interactor/ViewModel bunu duyup ekrana basabilsin
    func logout() throws {
        // 1. Firebase'den çıkış yap
        try Auth.auth().signOut()
        
        // 2. 🌟 GİZLİ KAHRAMAN: LoginView'a "kutuları temizle" diye bağır
        NotificationCenter.default.post(name: NSNotification.Name("UserLoggedOut"), object: nil)
        
        print("AuthManager: Çıkış yapıldı ve temizlik sinyali gönderildi.")
    }
}
