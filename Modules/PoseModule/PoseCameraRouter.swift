import SwiftUI

// 🌟 VIPER STANDARDI 1: Router için de bir anayasa (Protokol) yazıyoruz.
@MainActor
protocol AnyPoseCameraRouter {
    static func createModule(for exercise: ExerciseItem) -> AnyView
}

// 🌟 SWIFT 6 STANDARDI: İçerideki nesneler MainActor olduğu için burayı da korumaya alıyoruz.
@MainActor
class PoseCameraRouter: AnyPoseCameraRouter {
    
    static func createModule(for exercise: ExerciseItem) -> AnyView {
        // 1. Parçaları oluştur
        let presenter = PoseCameraPresenter(exercise: exercise)
        let interactor = PoseCameraInteractor(exercise: exercise)
        // let router = PoseCameraRouter() // İleride bu ekrandan başka bir ekrana geçiş olursa Router'ı da yaratıp Presenter'a bağlayabilirsin.
        
        // 2. Bağlantıları kur (Wiring - Dependency Injection)
        presenter.interactor = interactor
        interactor.delegate = presenter
        
        // 3. View'ı oluştur ve Presenter'ı ver
        let view = PoseCameraView(presenter: presenter)
        
        // 🌟 VIPER STANDARDI 2: some View yerine AnyView ile sarmalayarak döndür.
        return AnyView(view)
    }
}
