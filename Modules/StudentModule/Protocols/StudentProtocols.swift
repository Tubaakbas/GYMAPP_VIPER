import Foundation
import SwiftUI

// MARK: - Presenter Protocol
/// View katmanının (arayüzün) erişebileceği iş mantığı komutları ve durum (state) değişkenleri.
protocol AnyStudentPresenter: ObservableObject {
    var availableClasses: [GymClass] { get set }
    var currentUser: AppUser? { get set }
    var isLoading: Bool { get set }
    
    // Toast UI Durumları
    var showToast: Bool { get set }
    var toastMessage: String { get set }
    
    // View'dan Tetiklenecek Aksiyonlar
    func fetchInitialData()
    func joinClass(classId: String)
    func leaveClass(classId: String)
    func makePayment()
    func signOut()
    func hasTimeConflict(with targetClass: GymClass, userId: String) -> Bool
    
}

// MARK: - Interactor Protocol
/// Presenter'ın veritabanı (Firebase) işlemlerini başlatmak için kullandığı komutlar.
protocol AnyStudentInteractor {
    var output: StudentInteractorOutput? { get set }
    
    func fetchAvailableClasses()
    func fetchCurrentUser()
    func joinClass(targetClass: GymClass, user: AppUser, allClasses: [GymClass])
    func leaveClass(classId: String, userId: String)
    func updatePaymentStatus(userId: String)
    func signOut()
    func checkTimeConflict(with targetClass: GymClass, userId: String, allClasses: [GymClass]) -> Bool
}

// MARK: - Interactor Output Protocol
/// Interactor'ın veritabanı işlemleri bittiğinde Presenter'ı bilgilendirdiği komutlar.
protocol StudentInteractorOutput: AnyObject {
    func didFetchClasses(_ classes: [GymClass])
    func didFetchCurrentUser(_ user: AppUser?)
    func showToastMessage(_ message: String, isSuccess: Bool)
    func setLoadingState(_ isLoading: Bool)
    func onError(message: String)
}

// MARK: - Router Protocol
/// Modülün oluşturulması ve SwiftUI görünümlerine bağlanmasından sorumlu katman.
protocol AnyStudentRouter {
    static func createModule() -> AnyView
}
