import Foundation
import SwiftUI

// MARK: - Presenter -> View
protocol AnyTrainerPresenter: ObservableObject {
    var interactor: AnyTrainerInteractor? { get set }
    var router: AnyTrainerRouter? { get set }
    
    var classes: [GymClass] { get set }
    var enrolledStudents: [AppUser] { get set }
    var isLoading: Bool { get set }
    
    var showToast: Bool { get set }
    var toastMessage: String { get set }
    
    func fetchMyClasses()
    func addNewClass(title: String, date: Date, capacity: Int)
    func deleteClass(_ gymClass: GymClass)
    func fetchStudents(for studentIds: [String])
    func signOut()
}

// MARK: - Presenter -> Interactor
protocol AnyTrainerInteractor {
    var output: TrainerInteractorOutput? { get set }
    
    func loadClassesFromFirebase()
    func saveClassToFirebase(title: String, date: Date, capacity: Int)
    func deleteClassFromFirebase(id: String)
    func loadStudentsFromFirebase(studentIds: [String])
    func signOut()
}

// MARK: - Interactor -> Presenter
protocol TrainerInteractorOutput: AnyObject {
    func didFetchClasses(_ classes: [GymClass])
    func didAddClassSuccessfully()
    func didDeleteClassSuccessfully(id: String)
    func didFetchStudents(_ students: [AppUser]) // Eşitlendi
    func onError(message: String)
}

// MARK: - Router
protocol AnyTrainerRouter {
    static func createModule() -> AnyView
    func navigateToClassDetail(gymClass: GymClass, presenter: any AnyTrainerPresenter) -> AnyView
    
    func navigateToStudentDetail(student: AppUser) -> AnyView
}
