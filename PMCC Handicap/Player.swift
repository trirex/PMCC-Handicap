
import Foundation

struct Player: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var age: Int
    var gender: Gender
    var defaultTeeColor: TeeColor
}
