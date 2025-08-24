import SwiftUI
import Charts
import UniformTypeIdentifiers
import MessageUI
import MessageUI

struct HandicapReportView: View {
    var players: [Player]
    var scores: [ScoreEntry]

    @State private var selectedPlayer: Player?
    @State private var sortBy: HandicapSortOption = .handicap
    
    var body: some View {
        VStack(spacing: 0) {
            // Header with sort options and export button
            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Handicap Analysis")
                            .font(.title2)
                            .fontWeight(.semibold)
                        Text("Detailed player statistics")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    
                    Spacer()
                    
                    HStack(spacing: 12) {
                        // Export button
                        Button(action: exportHandicaps) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.subheadline)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(.blue.opacity(0.15), in: Capsule())
                                .foregroundStyle(.blue)
                        }
                        
                        // Sort picker
                        Menu {
                            ForEach(HandicapSortOption.allCases, id: \.self) { option in
                                Button(action: { sortBy = option }) {
                                    HStack {
                                        Text(option.displayName)
                                        if sortBy == option {
                                            Image(systemName: "checkmark")
                                        }
                                    }
                                }
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "arrow.up.arrow.down")
                                Text("Sort")
                            }
                            .font(.subheadline)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(.secondary.opacity(0.15), in: Capsule())
                            .foregroundStyle(.primary)
                        }
                    }
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
            .background(.regularMaterial)
            
            // Player reports list
            List {
                ForEach(sortedPlayersWithScores) { player in
                    PlayerHandicapSection(
                        player: player,
                        scores: playerScores(for: player.id),
                        isExpanded: selectedPlayer?.id == player.id
                    )
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            selectedPlayer = selectedPlayer?.id == player.id ? nil : player
                        }
                    }
                    .listRowBackground(Color(.secondarySystemGroupedBackground))
                    .listRowSeparator(.hidden)
                }
            }
            .listStyle(.insetGrouped)
        }
        .navigationTitle("Handicap Report")
        .navigationBarTitleDisplayMode(.large)
    }
    
    private var playersWithScores: [Player] {
        players.filter { player in
            scores.contains { $0.playerID == player.id }
        }
    }
    
    private var sortedPlayersWithScores: [Player] {
        switch sortBy {
        case .handicap:
            return playersWithScores.sorted { player1, player2 in
                let scores1 = playerScores(for: player1.id)
                let scores2 = playerScores(for: player2.id)
                
                let handicap1 = HandicapCalculator.adjustForTee(
                    usgaIndex: HandicapCalculator.calculateUSGAIndex(from: scores1, gender: player1.gender) ?? 0.0,
                    tee: player1.defaultTeeColor,
                    gender: player1.gender
                ) ?? 0.0
                
                let handicap2 = HandicapCalculator.adjustForTee(
                    usgaIndex: HandicapCalculator.calculateUSGAIndex(from: scores2, gender: player2.gender) ?? 0.0,
                    tee: player2.defaultTeeColor,
                    gender: player2.gender
                ) ?? 0.0
                
                return handicap1 < handicap2
            }
        case .name:
            return playersWithScores.sorted { $0.name < $1.name }
        }
    }
    
    private func playerScores(for playerID: UUID) -> [ScoreEntry] {
        scores.filter { $0.playerID == playerID }
    }
    
    // MARK: - Export Functionality
    
    private func exportHandicaps() {
        var messageText = ""
        
        for player in sortedPlayersWithScores {
            let playerScores = self.playerScores(for: player.id)
            let usgaIndex = HandicapCalculator.calculateUSGAIndex(from: playerScores, gender: player.gender) ?? 0.0
            let handicap = HandicapCalculator.adjustForTee(
                usgaIndex: usgaIndex,
                tee: player.defaultTeeColor,
                gender: player.gender
            ) ?? 0.0
            
            // Limit handicap to maximum of 18 for the report
            let limitedHandicap = min(Int(handicap), 18)
            
            messageText += "\(player.name) - \(player.defaultTeeColor.displayName): \(limitedHandicap)\n"
        }
        
        // URL encode the message text
        if let encodedText = messageText.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) {
            // Use empty recipient to ensure new message
            let smsURL = "sms:&body=\(encodedText)"
            if let url = URL(string: smsURL) {
                UIApplication.shared.open(url)
            }
        }
    }
}



// MARK: - Supporting Views (unchanged from original)

struct PlayerHandicapSection: View {
    let player: Player
    let scores: [ScoreEntry]
    let isExpanded: Bool
    
    private var usgaIndex: Double {
        HandicapCalculator.calculateUSGAIndex(from: scores, gender: player.gender) ?? 0.0
    }
    
    private var teeHandicaps: [(TeeColor, Double)] {
        TeeColor.allCases.map { tee in
            let handicap = HandicapCalculator.adjustForTee(usgaIndex: usgaIndex, tee: tee, gender: player.gender) ?? 0.0
            return (tee, handicap)
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Player header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(player.name)
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)
                    
                    Text("\(scores.count) rounds • USGA: \(String(format: "%.1f", usgaIndex))")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                // Preferred tee handicap
                VStack(alignment: .trailing, spacing: 2) {
                    let preferredHandicap = HandicapCalculator.adjustForTee(
                        usgaIndex: usgaIndex,
                        tee: player.defaultTeeColor,
                        gender: player.gender
                    ) ?? 0.0
                    
                    // Limit handicap to maximum of 18 for display
                    let limitedHandicap = min(Int(preferredHandicap), 18)
                    
                    Text("\(limitedHandicap)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)
                    
                    Text(player.defaultTeeColor.displayName)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(teeColorBackground(for: player.defaultTeeColor), in: Capsule())
                        .foregroundStyle(.white)
                }
                
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, 12)
            .contentShape(Rectangle())
            
            if isExpanded {
                VStack(spacing: 16) {
                    Divider()
                    
                    // All tee handicaps
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 12) {
                        ForEach(teeHandicaps, id: \.0.rawValue) { tee, handicap in
                            TeeHandicapCard(tee: tee, handicap: min(Int(handicap), 18))
                        }
                    }
                    
                    // Score trend chart
                    if scores.count > 1 {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Score Trend")
                                .font(.headline)
                                .foregroundStyle(.primary)
                            
                            Chart {
                                ForEach(scores.sorted(by: { $0.date < $1.date })) { score in
                                    LineMark(
                                        x: .value("Date", score.date),
                                        y: .value("Score", score.score)
                                    )
                                    .foregroundStyle(.blue.gradient)
                                    .lineStyle(StrokeStyle(lineWidth: 3))
                                    
                                    PointMark(
                                        x: .value("Date", score.date),
                                        y: .value("Score", score.score)
                                    )
                                    .foregroundStyle(.blue)
                                    .symbolSize(50)
                                }
                                
                                RuleMark(y: .value("Par", 72))
                                    .foregroundStyle(.gray)
                                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 5]))
                            }
                            .chartYAxisLabel("Score")
                            .chartXAxisLabel("Date")
                            .frame(height: 120)
                        }
                    }
                }
                .padding(.bottom, 8)
            }
        }
        .padding(.horizontal, 16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
    
    private func teeColorBackground(for tee: TeeColor) -> Color {
        switch tee {
        case .red: return .red
        case .gold: return .yellow
        case .white: return .gray
        case .blue: return .blue
        }
    }
}

struct TeeHandicapCard: View {
    let tee: TeeColor
    let handicap: Int
    
    var body: some View {
        VStack(spacing: 6) {
            Text(tee.displayName)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(.primary)
            
            Text("\(handicap)")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(teeColor)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8))
    }
    
    private var teeColor: Color {
        switch tee {
        case .red: return .red
        case .gold: return .yellow
        case .white: return .gray
        case .blue: return .blue
        }
    }
}

// MARK: - Sort Options

enum HandicapSortOption: CaseIterable {
    case handicap, name
    
    var displayName: String {
        switch self {
        case .handicap: return "Handicap (Low to High)"
        case .name: return "Name (A-Z)"
        }
    }
}
