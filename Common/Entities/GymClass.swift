import Foundation
import Firebase
@preconcurrency import FirebaseFirestore

struct GymClass: Identifiable, Codable, Sendable {
    @DocumentID var id: String?
    var title: String
    var instructorId: String
    var instructorName: String
    var date: Date
    var duration: Int
    var capacity: Int
    var enrolledStudents: [String]
    
    // Zengin Model (Rich Domain Model) Yaklaşımı
    var isFull: Bool {
        return enrolledStudents.count >= capacity
    }
}
