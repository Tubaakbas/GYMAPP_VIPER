import SwiftUI

class StudentRouter: AnyStudentRouter {
    static func createModule() -> AnyView {
        let presenter = StudentPresenter()
        let interactor = StudentInteractor()
        let router = StudentRouter()
        
        presenter.interactor = interactor
        presenter.router = router
        interactor.output = presenter
        
        // ARTIK StudentMainView DÖNDÜRÜYORUZ
        return AnyView(StudentMainView(presenter: presenter))
    }
}
