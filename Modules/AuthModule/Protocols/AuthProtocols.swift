import Foundation
import SwiftUI

// Presenter -> View
protocol AnyAuthPresenter: ObservableObject {
    var email: String { get set }
    var password: String { get set }
    var isLoading: Bool { get set }
    var errorMessage: String {get set}
    
    func login()
}

// Presenter -> Interactor
protocol AnyAuthInteractor {
    var output: AuthInteractorOutput? { get set }
    func signInWithFirebase(email: String, password: String)
}

// Interactor -> Presenter
protocol AuthInteractorOutput: AnyObject {
    func didLoginSuccessfully(user: AppUser)
    func onError(message: String)
}

// Router
protocol AnyAuthRouter {
    static func createModule() -> AnyView
    func navigateToDashboard(role: UserRole) -> AnyView
}
