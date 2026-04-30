import Foundation
import SwiftUI
import Combine

@MainActor
class AuthPresenter: ObservableObject, AnyAuthPresenter, AuthInteractorOutput {
    
    var interactor: AnyAuthInteractor?
    var router: AnyAuthRouter?
    
    @Published var email = "@gmail.com"
    @Published var password = "123456"
    @Published var isLoading = false
    @Published var errorMessage = ""
    @Published var currentView: AnyView?
    
    func login() {
        errorMessage = ""
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Lütfen e-posta ve şifre giriniz."
            return
        }
        
        isLoading = true
        // Interactor'a emir veriyoruz. (Firebase kodları burada yok!)
        interactor?.signInWithFirebase(email: email, password: password)
    }
    
    // MARK: - Interactor Output (Delegation)
    
    func didLoginSuccessfully(user: AppUser) {
        isLoading = false
        errorMessage = ""
        // Giriş başarılıysa Router'dan sayfa iste ve göster
        if let router = self.router {
            self.currentView = router.navigateToDashboard(role: user.role)
        }
    }
    
    func onError(message: String) {
        isLoading = false
        errorMessage = message
    }
}
