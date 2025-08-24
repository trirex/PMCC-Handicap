import Foundation

struct HandicapCalculator {
    // USGA Constants
    private static let standardSlope: Double = 113.0
    private static let standardPar: Double = 72.0
    
    static func calculateUSGAIndex(from scores: [ScoreEntry], gender: Gender) -> Double? {
        guard !scores.isEmpty else { return nil }

        // Sort by most recent, take up to 20
        let recentScores = Array(scores.sorted { $0.date > $1.date }.prefix(20))

        // Calculate differentials using gender-specific ratings
        var differentials: [Double] = []
        for entry in recentScores {
            let slope = Double(entry.teeColor.slope(for: gender))
            let rating = entry.teeColor.rating(for: gender)
            
            let diff = (Double(entry.score) - rating) * standardSlope / slope
            differentials.append(diff)
        }

        let count = differentials.count
        guard count > 0 else { return nil }

        // Determine number of scores to average per USGA rules
        let numToUse: Int
        switch count {
        //case 1...2:
        //    return nil // Not enough scores for valid handicap
        //case 3:
        //    // Use 1 best score and subtract 2 from differential
        //    if let best = differentials.min() {
        //        let adjusted = max(0, best - 2.0)
        //        return (adjusted * 10).rounded(.down) / 10.0
        //    } else {
        //        return nil
        //    }calculatePlayingHandicap
        case 1...5: numToUse = 1
        case 6...8: numToUse = 2
        case 9...11: numToUse = 3
        case 12...14: numToUse = 4
        case 15...16: numToUse = 5
        case 17: numToUse = 6
        case 18: numToUse = 7
        case 19...20: numToUse = 8
        default: numToUse = 8 // For more than 20 scores (shouldn't happen due to prefix(20))
        }

        // Take the best differentials and average them
        let bestDifferentials = differentials.sorted().prefix(numToUse)
        let average = bestDifferentials.reduce(0, +) / Double(bestDifferentials.count)
        
        // Round down to nearest tenth
        return (average * 10).rounded(.down) / 10.0
    }

    static func adjustForTee(usgaIndex: Double?, tee: TeeColor, gender: Gender) -> Double? {
        guard let index = usgaIndex else { return nil }

        let slope = Double(tee.slope(for: gender))
        let rating = tee.rating(for: gender)

        // Calculate course handicap using gender-specific slope and rating
        let courseHandicap = index * slope / standardSlope + (rating - standardPar)
        
        // Round to nearest whole number
        return round(courseHandicap)
    }
}
