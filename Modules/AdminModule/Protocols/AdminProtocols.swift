import Foundation
import SwiftUI

// MARK: - Presenter Protocol (Arayüz ve İş Mantığı Köprüsü)
// 🌟 DÜZELTME: Protokol 'ObservableObject' olamaz.
// SwiftUI'da View, Presenter'ın PROTOKOLÜNÜ değil, kendisini (Class) StateObject olarak tutar.
protocol AnyAdminPresenter: AnyObject {
    var students: [AppUser] { get set }
    var trainers: [AppUser] { get set }
    var filteredUsers: [AppUser] { get }
    var searchText: String { get set }
    var selectedTab: Int { get set }
    var isLoading: Bool { get set }
    
    var toastMessage: String { get set }
    var showToast: Bool { get set }
    
    func loadData()
    func deleteUser(userId: String, role: UserRole)
    func addStudent(fullName: String, email: String, phone: String, gender: String, birthDate: Date, subscriptionEndDate: Date)
    func addTrainer(fullName: String, email: String, phone: String, gender: String, birthDate: Date, branch: String)
    func updateSubscriptionDate(userId: String, newDate: Date)
    func signOut()
    // Test için eklendi
    func startStressTest()
    func endStressTest()
}

// MARK: - Interactor Protocol (Veritabanı Motoru)
protocol AnyAdminInteractor {
    var output: AdminInteractorOutput? { get set }
    
    func fetchUsers()
    func deleteUser(userId: String, role: UserRole)
    func saveStudentToFirebase(fullName: String, email: String, phone: String, gender: String, birthDate: Date, subscriptionEndDate: Date)
    func saveTrainerToFirebase(fullName: String, email: String, phone: String, gender: String, birthDate: Date, branch: String)
    func updateSubscriptionDate(userId: String, newDate: Date)
    func signOut()
    // Test için eklendi
    func prepareStressTestData(currentTrainers: [AppUser])
    func restoreAfterStressTest()
}

// MARK: - Interactor Output Protocol (Sonuç Bildirimi)
protocol AdminInteractorOutput: AnyObject {
    func didFetchStudents(_ students: [AppUser])
    func didFetchTrainers(_ trainers: [AppUser])
    func showToastMessage(_ message: String)
    func setLoadingState(_ isLoading: Bool)
    // Interactor bunu çağıracak, Presenter cevap verecek.
    func didDeleteUserSuccess(userId: String, role: UserRole)
    //Test için eklendi
    func didPrepareStressData(_ fakeTrainers: [AppUser])
}

// MARK: - Router Protocol
protocol AnyAdminRouter {
    static func createModule() -> AnyView
    func navigateToUserDetail(user: AppUser, presenter: AdminPresenter) -> AnyView
}
