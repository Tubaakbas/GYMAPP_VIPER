import SwiftUI

class AdminRouter: AnyAdminRouter {
    static func createModule() -> AnyView {
        let presenter = AdminPresenter()
        let interactor = AdminInteractor()
        let router = AdminRouter()
        
        presenter.interactor = interactor
        presenter.router = router
        interactor.output = presenter
        
        return AnyView(AdminDashboardView(presenter: presenter))
    }
    
    // MARK: - Detay Sayfasına Yönlendirme
    // Bu fonksiyon seçilen kullanıcıyı ve mevcut presenter'ı ORTAK (Shared) detay sayfasına taşır
    func navigateToUserDetail(user: AppUser, presenter: AdminPresenter) -> AnyView {
        let destination = SharedUserDetailView(
            user: user,
            isAdmin: true, // 🌟 Admin olduğu için tarih seçici açık gidiyor
            onSaveNewDate: { yeniTarih in
                if let userId = user.id {
                    // Sayfa VIPER'ı bilmez ama butona basınca bu closure çalışıp Presenter'a emir verir!
                    presenter.updateSubscriptionDate(userId: userId, newDate: yeniTarih)
                }
            }
        )
        return AnyView(destination)
    }
}
