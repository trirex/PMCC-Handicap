
import Foundation

enum TeeColor: String, CaseIterable, Codable, Identifiable {
    case red, gold, white, blue

    var id: String { self.rawValue }

    var displayName: String {
        switch self {
        case .red: return "Red"
        case .gold: return "Gold"
        case .white: return "White"
        case .blue: return "Blue"
        }
    }

    func rating(for gender: Gender) -> Double {
        switch (self, gender) {
        case (.red, .male): return 65.1
        case (.red, .female): return 70.6
        case (.gold, .male): return 66.5
        case (.gold, .female): return 72.2
        case (.white, .male): return 69.7
        case (.white, .female): return 75.1
        case (.blue, .male): return 71.6
        case (.blue, .female): return 77.5
        }
    }

    func slope(for gender: Gender) -> Int {
        switch (self, gender) {
        case (.red, .male): return 110
        case (.red, .female): return 120
        case (.gold, .male): return 115
        case (.gold, .female): return 125
        case (.white, .male): return 123
        case (.white, .female): return 130
        case (.blue, .male): return 128
        case (.blue, .female): return 135
        }
    }
}
