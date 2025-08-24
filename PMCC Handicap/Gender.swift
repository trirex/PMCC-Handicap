
import Foundation

enum Gender: String, CaseIterable, Codable, Identifiable {
    case male
    case female

    var id: String { self.rawValue }

    var displayName: String {
        switch self {
        case .male: return "Male"
        case .female: return "Female"
        }
    }
}
