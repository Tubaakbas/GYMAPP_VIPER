import SwiftUI

class AuthRouter: AnyAuthRouter {
    static func createModule() -> AnyView {
        let presenter = AuthPresenter()
        let interactor = AuthInteractor()
        let router = AuthRouter()
        
        presenter.interactor = interactor
        presenter.router = router
        interactor.output = presenter
        
        return AnyView(LoginView(presenter: presenter))
    }
    
    func navigateToDashboard(role: UserRole) -> AnyView {
        switch role {
        case .admin:
            return AdminRouter.createModule()
        case .trainer:
            return TrainerRouter.createModule()
        case .student:
            return StudentRouter.createModule()
        }
    }
}
