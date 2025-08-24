
import Foundation

struct ScoreEntry: Identifiable, Codable {
    var id = UUID()
    var playerID: UUID
    var date: Date
    var score: Int
    var teeColor: TeeColor
}
