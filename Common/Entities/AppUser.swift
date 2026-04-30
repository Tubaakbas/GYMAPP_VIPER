import Foundation
import FirebaseFirestore

// MARK: - Role Specific Details
struct StudentDetails: Codable, Equatable, Sendable {
    var paymentStatus: Bool
    var subscriptionEndDate: Date?
}

struct TrainerDetails: Codable, Equatable, Sendable {
    var branch: String
}

// MARK: - User Role Enum
enum UserRole: Codable, Equatable, Sendable {
    case admin
    case student(StudentDetails)
    case trainer(TrainerDetails)
    
    // 🌟 1. ADIM: Klasör isimlerimizi net olarak belirliyoruz
    enum CodingKeys: String, CodingKey {
        case admin, student, trainer
    }
    
    // 🌟 2. ADIM: Firebase'den okurken o gizli _0 saçmalığını engelliyoruz
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        if container.contains(.student), let details = try? container.decode(StudentDetails.self, forKey: .student) {
            self = .student(details)
        } else if container.contains(.trainer), let details = try? container.decode(TrainerDetails.self, forKey: .trainer) {
            self = .trainer(details)
        } else if container.contains(.admin) {
            self = .admin
        } else {
            self = .admin // Hata durumunda varsayılan
        }
    }
    
    // 🌟 3. ADIM: Firebase'e kaydederken dümdüz (Flat) kaydediyoruz
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .admin:
            try container.encode([String: String](), forKey: .admin) // Admin için boş map
        case .student(let details):
            try container.encode(details, forKey: .student) // Dümdüz, _0 olmadan kaydet
        case .trainer(let details):
            try container.encode(details, forKey: .trainer) // Dümdüz, _0 olmadan kaydet
        }
    }
    
    var rawValue: String {
        switch self {
        case .admin: return "admin"
        case .student: return "student"
        case .trainer: return "trainer"
        }
    }
}

// MARK: - App User Model
struct AppUser: Identifiable, Codable, Sendable, Equatable {
    @DocumentID var id: String?
    var email: String
    var fullName: String
    var role: UserRole
    
    var phoneNumber: String?
    var gender: String?
    var birthDate: Date?

    // MARK: - Güvenli Erişim Yardımcıları
    var studentDetails: StudentDetails? {
        if case .student(let details) = role { return details }
        return nil
    }
    
    var trainerDetails: TrainerDetails? {
        if case .trainer(let details) = role { return details }
        return nil
    }

    var isPaidStudent: Bool {
        return studentDetails?.paymentStatus ?? false
    }
    
    var trainerBranch: String? {
        return trainerDetails?.branch
    }
}

