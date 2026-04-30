import Foundation
import SwiftUI

class TrainerRouter: AnyTrainerRouter {
    
    // 1. VIPER Modülünü ayağa kaldıran ana fonksiyon
    static func createModule() -> AnyView {
        let presenter = TrainerPresenter()
        let interactor = TrainerInteractor()
        let router = TrainerRouter()
        
        presenter.interactor = interactor
        presenter.router = router
        interactor.output = presenter
        
        return AnyView(TrainerDashboardView(presenter: presenter))
    }
    
    // 2. Ders Detayına Yönlendirme Fonksiyonu
    func navigateToClassDetail(gymClass: GymClass, presenter: any AnyTrainerPresenter) -> AnyView {
        if let concretePresenter = presenter as? TrainerPresenter {
            // Senin yazdığın o şık arayüze dersi ve presenter'ı yolluyoruz
            return AnyView(TrainerClassDetailView(gymClass: gymClass, presenter: concretePresenter))
        } else {
            return AnyView(Text("Yönlendirme Hatası!"))
        }
    }
    
    // 🌟 3. BUNU EKLEMEZSEN EĞİTMEN ÖĞRENCİ DETAYINI GÖREMEZ!
    // Eğitmen, dersine katılan bir öğrenciye tıkladığında bu çalışır
    func navigateToStudentDetail(student: AppUser) -> AnyView {
        let destination = SharedUserDetailView(
            user: student,
            isAdmin: false, // Eğitmen olduğu için tarih seçici kapalı (Sadece Görüntüleme)
            onSaveNewDate: nil // Güncelleme yetkisi yok
        )
        return AnyView(destination)
    }
}
