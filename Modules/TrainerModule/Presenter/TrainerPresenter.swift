import Foundation
import UIKit
import FirebaseAuth
import Combine

@MainActor
class TrainerPresenter: ObservableObject, AnyTrainerPresenter, TrainerInteractorOutput {
    
    var interactor: AnyTrainerInteractor?
    var router: AnyTrainerRouter?
    
    @Published var classes: [GymClass] = []
    @Published var enrolledStudents: [AppUser] = []
    @Published var isLoading: Bool = false
    
    @Published var showToast: Bool = false
    @Published var toastMessage: String = ""
    
    // MARK: - View Inputs
    
    func fetchMyClasses() {
        isLoading = true
        interactor?.loadClassesFromFirebase()
    }
    
    func signOut() {
        interactor?.signOut()
    }
    
    func addNewClass(title: String, date: Date, capacity: Int) {
        isLoading = true
        interactor?.saveClassToFirebase(title: title, date: date, capacity: capacity)
    }
    
    func deleteClass(_ gymClass: GymClass) {
        guard let id = gymClass.id else { return }
        isLoading = true
        interactor?.deleteClassFromFirebase(id: id)
    }
    
    func fetchStudents(for studentIds: [String]) {
        self.enrolledStudents = []
        guard !studentIds.isEmpty else { return }
        isLoading = true
        interactor?.loadStudentsFromFirebase(studentIds: studentIds)
    }
    
    // MARK: - Toast Helper
    
    func showToastMessage(_ message: String, isSuccess: Bool) {
        self.toastMessage = message
        self.showToast = true
        
        let hapticType: UINotificationFeedbackGenerator.FeedbackType = isSuccess ? .success : .error
        HapticManager.shared.notification(type: hapticType)
        
        Task { [weak self] in
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            self?.showToast = false
        }
    }
    
    // MARK: - Interactor Outputs
    
    func didFetchClasses(_ classes: [GymClass]) {
        self.classes = classes
        self.isLoading = false
    }
    
    func didAddClassSuccessfully() {
        self.isLoading = false
        showToastMessage("Ders başarıyla eklendi!", isSuccess: true)
    }
    
    func didDeleteClassSuccessfully(id: String) {
        self.isLoading = false
        showToastMessage("Ders silindi.", isSuccess: false) // Silme işleminde 'error' (titreşim) geri bildirimi UI için daha uygun
    }
    
    func didFetchStudents(_ students: [AppUser]) {
        self.enrolledStudents = students
        self.isLoading = false
    }
    
    func onError(message: String) {
        self.isLoading = false
        showToastMessage(message, isSuccess: false)
    }
}
