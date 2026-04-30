import Foundation
import UIKit
import FirebaseAuth
import Combine

@MainActor
class StudentPresenter: AnyStudentPresenter, StudentInteractorOutput {
    
    
    func hasTimeConflict(with targetClass: GymClass, userId: String) -> Bool {
        return interactor?.checkTimeConflict(
            with: targetClass,
            userId: userId,
            allClasses: self.availableClasses
        ) ?? false
    }
    
    
    var interactor: AnyStudentInteractor?
    var router: AnyStudentRouter?
    
    @Published var availableClasses: [GymClass] = []
    @Published var currentUser: AppUser?
    @Published var isLoading = false
    @Published var showToast = false
    @Published var toastMessage = ""
    
    // MARK: - View Inputs
    func fetchInitialData() {
        isLoading = true
        interactor?.fetchCurrentUser()
        interactor?.fetchAvailableClasses()
    }
    
    func joinClass(classId: String) {
        guard let user = currentUser else {
            showToastMessage("⚠️ Kullanıcı bilgisi yükleniyor, tekrar deneyin.", isSuccess: false)
            return
        }
        guard let targetClass = availableClasses.first(where: { $0.id == classId }) else { return }
        
        interactor?.joinClass(targetClass: targetClass, user: user, allClasses: availableClasses)
    }
    
    func leaveClass(classId: String) {
        guard let userId = currentUser?.id else { return }
        interactor?.leaveClass(classId: classId, userId: userId)
    }
    
    func makePayment() {
        guard let userId = currentUser?.id else { return }
        isLoading = true
        interactor?.updatePaymentStatus(userId: userId)
    }
    
    func signOut() {
        interactor?.signOut()
    }
    
    // MARK: - Interactor Outputs
    func didFetchClasses(_ classes: [GymClass]) {
        self.availableClasses = classes
        self.isLoading = false
    }
    
    func didFetchCurrentUser(_ user: AppUser?) {
        self.currentUser = user
    }
    
    func setLoadingState(_ isLoading: Bool) {
        self.isLoading = isLoading
    }
    
    func onError(message: String) {
        self.isLoading = false
        self.showToastMessage(message, isSuccess: false)
    }
    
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
}
