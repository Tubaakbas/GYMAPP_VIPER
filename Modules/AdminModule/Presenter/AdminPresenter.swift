import Foundation
import Combine
import UIKit

// 🌟 SWIFT 6 ÇÖZÜMÜ: Sınıfın tamamı UI güncellediği için @MainActor ile zırhlandı.
@MainActor
class AdminPresenter: ObservableObject, AnyAdminPresenter, AdminInteractorOutput {
    
    var interactor: AnyAdminInteractor?
    var router: AdminRouter?
    
    @Published var students: [AppUser] = []
    @Published var trainers: [AppUser] = []
    @Published var isLoading: Bool = false
    
    @Published var searchText: String = ""
    @Published var selectedTab: Int = 0
    
    @Published var toastMessage: String = ""
    @Published var showToast: Bool = false
    
    var filteredUsers: [AppUser] {
        let currentList = (selectedTab == 0) ? students : trainers
        
        if searchText.isEmpty { return currentList }
        return currentList.filter { user in
            user.fullName.localizedCaseInsensitiveContains(searchText) ||
            user.email.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    func loadData() {
        isLoading = true
        interactor?.fetchUsers()
    }
    
    func didDeleteUserSuccess(userId: String, role: UserRole) {
        self.isLoading = false
        self.showToastMessage("✅ Başarıyla silindi.")
    }
    
    func addStudent(fullName: String, email: String, phone: String, gender: String, birthDate: Date, subscriptionEndDate: Date) {
        isLoading = true
        interactor?.saveStudentToFirebase(fullName: fullName, email: email, phone: phone, gender: gender, birthDate: birthDate, subscriptionEndDate: subscriptionEndDate)
    }
    
    func addTrainer(fullName: String, email: String, phone: String, gender: String, birthDate: Date, branch: String) {
        isLoading = true
        interactor?.saveTrainerToFirebase(fullName: fullName, email: email, phone: phone, gender: gender, birthDate: birthDate, branch: branch)
    }
    
    func updateSubscriptionDate(userId: String, newDate: Date) {
        interactor?.updateSubscriptionDate(userId: userId, newDate: newDate)
    }
    
    func deleteUser(userId: String, role: UserRole) {
        self.isLoading = true
        interactor?.deleteUser(userId: userId, role: role)
    }
    
    func didFetchStudents(_ students: [AppUser]) {
        self.students = students
        self.isLoading = false
    }
    
    func didFetchTrainers(_ trainers: [AppUser]) {
        self.trainers = trainers
        self.isLoading = false
    }
    
    func setLoadingState(_ state: Bool) {
        self.isLoading = state
    }
    
    func signOut() {
        interactor?.signOut()
    }
    
    // ================================================================
    // MARK: - STRESS TEST (Köprü Fonksiyonlar)
    // ============================================================
    
    // View butona bastığında burayı çağırır
    func startStressTest() {
        // Elimizdeki gerçek eğitmenleri Interactor'a yollayıp "Bunları 1000'e tamamla" diyoruz
        interactor?.prepareStressTestData(currentTrainers: self.trainers)
    }
    
    // Interactor 1000 veriyi hazırladığında buraya döner
    func didPrepareStressData(_ fakeTrainers: [AppUser]) {
        self.selectedTab = 1 // Otomatik Eğitmenler sekmesine geç
        self.trainers = fakeTrainers // Arayüzü 1000 veriyle doldur
    }
    
    // Test bitince arayüzü sıfırlamak için View burayı çağırır
    func endStressTest() {
        self.trainers.removeAll()
        interactor?.restoreAfterStressTest()
    }
    
    func showToastMessage(_ message: String) {
        self.toastMessage = message
        self.showToast = true
        
        Task { [weak self] in
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            self?.showToast = false
        }
    }
}
