import SwiftUI

// MARK: - Supporting Views (defined first)

struct CompactScoreCardView: View {
    let score: ScoreEntry
    let player: Player?
    let onEdit: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // Score display
            Text("\(score.score)")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(.primary)
                .frame(width: 45)
            
            // Player info
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(player?.name ?? "Unknown")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    
                    // Tee color indicator
                    Circle()
                        .fill(score.teeColor.color)
                        .frame(width: 10, height: 10)
                        .overlay(Circle().stroke(.secondary, lineWidth: 0.5))
                }
                
                Text(DateFormatter.compactDate.string(from: score.date))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            // Edit button
            Button(action: onEdit) {
                Image(systemName: "pencil")
                    .font(.subheadline)
                    .foregroundStyle(.blue)
                    .padding(6)
                    .background(.blue.opacity(0.1), in: Circle())
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10))
        .dynamicTypeSize(...DynamicTypeSize.large) // Limit font size
    }
}

struct ScoreManagementView: View {
    @ObservedObject var scoreStore: ScoreStore
    @ObservedObject var playerStore: PlayerStore
    @Environment(\.presentationMode) var presentationMode
    
    @State private var searchText = ""
    @State private var selectedPlayer: Player?
    @State private var showingPlayerPicker = false
    @State private var sortBy: ScoreSortOption = .dateNewest
    @State private var editingScore: ScoreEntry?
    @State private var selectedPlayerForReport: Player?
    @State private var showingPlayerPickerForShare = false
    
    // Date filtering
    @State private var enableDateFilter = false
    @State private var startDate = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
    @State private var endDate = Date()
    
    private var filteredScores: [ScoreEntry] {
        return applyFiltersAndSort(to: scoreStore.scores)
    }
    
    private func applyFiltersAndSort(to scores: [ScoreEntry]) -> [ScoreEntry] {
        var filteredScores = scores
        
        // Apply player filter
        filteredScores = applyPlayerFilter(to: filteredScores)
        
        // Apply date filter
        filteredScores = applyDateFilter(to: filteredScores)
        
        // Apply search filter
        filteredScores = applySearchFilter(to: filteredScores)
        
        // Apply sorting
        return applySorting(to: filteredScores)
    }
    
    private func applyPlayerFilter(to scores: [ScoreEntry]) -> [ScoreEntry] {
        guard let selectedPlayer = selectedPlayer else { return scores }
        return scores.filter { $0.playerID == selectedPlayer.id }
    }
    
    private func applyDateFilter(to scores: [ScoreEntry]) -> [ScoreEntry] {
        guard enableDateFilter else { return scores }
        
        let startOfStartDate = Calendar.current.startOfDay(for: startDate)
        let endOfEndDate = Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: endDate)) ?? endDate
        
        return scores.filter { score in
            score.date >= startOfStartDate && score.date <= endOfEndDate
        }
    }
    
    private func applySearchFilter(to scores: [ScoreEntry]) -> [ScoreEntry] {
        guard !searchText.isEmpty else { return scores }
        
        return scores.filter { score in
            guard let player = playerStore.players.first(where: { $0.id == score.playerID }) else {
                return false
            }
            return player.name.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    private func applySorting(to scores: [ScoreEntry]) -> [ScoreEntry] {
        switch sortBy {
        case .dateNewest:
            return scores.sorted { $0.date > $1.date }
        case .dateOldest:
            return scores.sorted { $0.date < $1.date }
        case .scoreLowest:
            return scores.sorted { $0.score < $1.score }
        case .scoreHighest:
            return scores.sorted { $0.score > $1.score }
        case .playerName:
            return scores.sorted { score1, score2 in
                let player1Name = playerStore.players.first { $0.id == score1.playerID }?.name ?? ""
                let player2Name = playerStore.players.first { $0.id == score2.playerID }?.name ?? ""
                return player1Name < player2Name
            }
        }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                // Compact Stats and Actions Row
                statsAndActionsSection
                
                // Compact Filter Controls
                filterControlsSection
                
                // Scores List
                scoresListSection
                
                Spacer(minLength: 10)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationBarHidden(true)
        .safeAreaInset(edge: .top) {
            navigationBarSection
        }
        .dynamicTypeSize(...DynamicTypeSize.large) // Apply font size limit to entire view
        .sheet(isPresented: $showingPlayerPickerForShare) {
            PlayerPickerForShareView(
                players: playerStore.players,
                onPlayerSelected: { player in
                    selectedPlayerForReport = player
                }
            )
        }
        .sheet(item: $selectedPlayerForReport) { player in
            PlayerHandicapReportView(
                player: player,
                scores: scoreStore.scores.filter { $0.playerID == player.id }
            )
        }
        .sheet(isPresented: $showingPlayerPicker) {
            PlayerPickerView(
                players: playerStore.players,
                selectedPlayer: $selectedPlayer
            )
        }
        .sheet(item: $editingScore) { score in
            ScoreEditView(
                score: score,
                scoreStore: scoreStore,
                playerStore: playerStore
            )
        }
    }
    
    private var averageScoreText: String {
        guard !filteredScores.isEmpty else { return "0" }
        let avg = filteredScores.map { $0.score }.reduce(0, +) / filteredScores.count
        return "\(avg)"
    }
    
    // MARK: - View Sections
    
    private var statsAndActionsSection: some View {
        VStack(spacing: 12) {
            // Stats row
            HStack(spacing: 12) {
                // Total Scores
                HStack(spacing: 8) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.title3)
                        .foregroundStyle(.green)
                    
                    VStack(alignment: .leading, spacing: 0) {
                        Text("\(filteredScores.count)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                        
                        Text("Scores")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                
                Spacer()
                
                // Average Score
                HStack(spacing: 8) {
                    Image(systemName: "target")
                        .font(.title3)
                        .foregroundStyle(.orange)
                    
                    VStack(alignment: .leading, spacing: 0) {
                        Text(averageScoreText)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                        
                        Text("Average")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                
                Spacer()
                
                // Report Button (compact)
                Button(action: { showingPlayerPickerForShare = true }) {
                    Image(systemName: "doc.text.fill")
                        .font(.title2)
                        .foregroundStyle(.blue)
                        .padding(12)
                        .background(.blue.opacity(0.1), in: Circle())
                }
                .disabled(playerStore.players.isEmpty)
                .opacity(playerStore.players.isEmpty ? 0.4 : 1.0)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
        }
        .padding(.horizontal)
    }
    
    private var filterControlsSection: some View {
        VStack(spacing: 10) {
            // Search and main controls row
            HStack(spacing: 8) {
                searchField
                playerFilterButton
                clearFilterButton
                sortMenuButton
            }
            
            // Date filter section
            if enableDateFilter || true { // Always show toggle for easy access
                dateFilterSection
            }
        }
        .padding(.horizontal)
    }
    
    private var searchField: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .font(.caption)
                .foregroundStyle(.secondary)
            TextField("Search...", text: $searchText)
                .font(.subheadline)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
    }
    
    private var playerFilterButton: some View {
        Button(action: { showingPlayerPicker = true }) {
            HStack(spacing: 4) {
                Image(systemName: "person.circle")
                    .font(.caption)
                Text(selectedPlayer?.name ?? "All")
                    .font(.subheadline)
                    .lineLimit(1)
                Image(systemName: "chevron.down")
                    .font(.system(size: 10))
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
            .foregroundStyle(.primary)
        }
    }
    
    @ViewBuilder
    private var clearFilterButton: some View {
        if selectedPlayer != nil {
            Button(action: { selectedPlayer = nil }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    private var sortMenuButton: some View {
        Menu {
            ForEach(ScoreSortOption.allCases, id: \.self) { option in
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
            Image(systemName: "arrow.up.arrow.down")
                .font(.caption)
                .foregroundStyle(.primary)
                .padding(6)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
        }
    }
    
    private var dateFilterSection: some View {
        VStack(spacing: 8) {
            // Date toggle
            HStack {
                Toggle("Date Filter", isOn: $enableDateFilter)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Spacer()
            }
            
            if enableDateFilter {
                datePickersSection
                quickDateButtonsSection
            }
        }
        .padding(10)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10))
    }
    
    private var datePickersSection: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("From")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                DatePicker("", selection: $startDate, displayedComponents: .date)
                    .labelsHidden()
                    .datePickerStyle(.compact)
                    .scaleEffect(0.9)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text("To")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                DatePicker("", selection: $endDate, displayedComponents: .date)
                    .labelsHidden()
                    .datePickerStyle(.compact)
                    .scaleEffect(0.9)
            }
            
            Spacer()
        }
    }
    
    private var quickDateButtonsSection: some View {
        HStack(spacing: 6) {
            Button("1W") {
                startDate = Calendar.current.date(byAdding: .weekOfYear, value: -1, to: Date()) ?? Date()
                endDate = Date()
            }
            .buttonStyle(.bordered)
            .controlSize(.mini)
            
            Button("1M") {
                startDate = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
                endDate = Date()
            }
            .buttonStyle(.bordered)
            .controlSize(.mini)
            
            Button("3M") {
                startDate = Calendar.current.date(byAdding: .month, value: -3, to: Date()) ?? Date()
                endDate = Date()
            }
            .buttonStyle(.bordered)
            .controlSize(.mini)
            
            Spacer()
        }
    }
    
    @ViewBuilder
    private var scoresListSection: some View {
        if filteredScores.isEmpty {
            emptyStateSection
        } else {
            scoresListContent
        }
    }
    
    private var emptyStateSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "tray")
                .font(.title)
                .foregroundStyle(.secondary)
            
            Text("No Scores Found")
                .font(.title3)
                .fontWeight(.medium)
                .foregroundStyle(.primary)
            
            Text(searchText.isEmpty && selectedPlayer == nil && !enableDateFilter ?
                 "No scores recorded yet" :
                 "Try adjusting filters")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 30)
    }
    
    private var scoresListContent: some View {
        LazyVStack(spacing: 8) {
            ForEach(filteredScores) { score in
                CompactScoreCardView(
                    score: score,
                    player: playerStore.players.first { $0.id == score.playerID },
                    onEdit: { editingScore = score }
                )
            }
        }
        .padding(.horizontal)
    }
    
    private var navigationBarSection: some View {
        HStack {
            Button(action: {
                presentationMode.wrappedValue.dismiss()
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                        .font(.subheadline)
                    Text("Back")
                        .font(.subheadline)
                }
                .foregroundStyle(.blue)
            }
            
            Spacer()
            
            Text("Score Management")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.primary)
            
            Spacer()
            
            // Invisible placeholder for balance
            HStack(spacing: 4) {
                Image(systemName: "chevron.left")
                    .font(.subheadline)
                Text("Back")
                    .font(.subheadline)
            }
            .opacity(0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(.regularMaterial)
    }
    
    // Helper function to determine which scores are used for handicap calculation
    private func getScoresUsedForHandicap(scores: [ScoreEntry], gender: Gender) -> Set<UUID> {
        guard !scores.isEmpty else { return Set<UUID>() }
        
        // Mirror the handicap calculation logic to identify which scores are used
        let recentScores = Array(scores.sorted { $0.date > $1.date }.prefix(20))
        
        // Calculate differentials with score IDs
        var differentialsWithIDs: [(differential: Double, scoreID: UUID)] = []
        for entry in recentScores {
            let slope = Double(entry.teeColor.slope(for: gender))
            let rating = entry.teeColor.rating(for: gender)
            let diff = (Double(entry.score) - rating) * 113.0 / slope
            differentialsWithIDs.append((differential: diff, scoreID: entry.id))
        }
        
        let count = differentialsWithIDs.count
        guard count > 0 else { return Set<UUID>() }
        
        // Determine number of scores to use per USGA rules (same logic as HandicapCalculator)
        let numToUse: Int
        switch count {
        case 1...5: numToUse = 1
        case 6...8: numToUse = 2
        case 9...11: numToUse = 3
        case 12...14: numToUse = 4
        case 15...16: numToUse = 5
        case 17: numToUse = 6
        case 18: numToUse = 7
        case 19...20: numToUse = 8
        default: numToUse = 8
        }
        
        // Get the IDs of the best (lowest) differentials
        let bestDifferentials = differentialsWithIDs.sorted { $0.differential < $1.differential }.prefix(numToUse)
        return Set(bestDifferentials.map { $0.scoreID })
    }
}

struct PlayerHandicapReportView: View {
    let player: Player
    let scores: [ScoreEntry]
    @Environment(\.presentationMode) var presentationMode
    @State private var showingShareSheet = false
    
    private var reportText: String {
        generatePlayerScoreReport(for: player, scores: scores)
    }
    
    private var sortedScores: [ScoreEntry] {
        scores.sorted { $0.date > $1.date }
    }
    
    private var displayScores: [ScoreEntry] {
        Array(sortedScores.prefix(20))
    }
    
    private var handicapUsedScores: Set<UUID> {
        getScoresUsedForHandicap(scores: displayScores, gender: player.gender)
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(spacing: 12) {
                        Circle()
                            .fill(.blue.gradient)
                            .frame(width: 80, height: 80)
                            .overlay(
                                Text(String(player.name.prefix(1)).uppercased())
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundStyle(.white)
                            )
                        
                        Text(player.name)
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("Handicap Report")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top)
                    
                    // Summary Statistics
                    summarySection
                    
                    // Handicap Information
                    handicapSection
                    
                    // Recent Scores
                    if !displayScores.isEmpty {
                        recentScoresSection
                    }
                    
                    Spacer(minLength: 20)
                }
                .padding(.horizontal)
            }
            .background(Color(.systemGroupedBackground))
            .navigationBarHidden(true)
            .safeAreaInset(edge: .top) {
                navigationBarSection
            }
        }
        .sheet(isPresented: $showingShareSheet) {
            ActivityViewController(activityItems: [reportText])
        }
    }
    
    private var navigationBarSection: some View {
        HStack {
            Button("Done") {
                presentationMode.wrappedValue.dismiss()
            }
            .font(.body)
            .foregroundStyle(.blue)
            
            Spacer()
            
            Text("Handicap Report")
                .font(.headline)
                .fontWeight(.semibold)
            
            Spacer()
            
            Button(action: { showingShareSheet = true }) {
                Image(systemName: "square.and.arrow.up")
                    .font(.body)
                    .foregroundStyle(.blue)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        .background(.regularMaterial)
    }
    
    private var summarySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Summary Statistics")
                .font(.headline)
                .foregroundStyle(.primary)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                StatCard(
                    title: "Total Scores",
                    value: "\(scores.count)",
                    icon: "chart.bar.fill",
                    color: .blue
                )
                
                StatCard(
                    title: "Average Score",
                    value: averageScoreText,
                    icon: "target",
                    color: .orange
                )
                
                StatCard(
                    title: "Best Score",
                    value: "\(scores.map { $0.score }.min() ?? 0)",
                    icon: "trophy.fill",
                    color: .green
                )
                
                StatCard(
                    title: "Worst Score",
                    value: "\(scores.map { $0.score }.max() ?? 0)",
                    icon: "chart.line.downtrend.xyaxis",
                    color: .red
                )
            }
        }
        .padding(20)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
    
    private var handicapSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("USGA Handicap")
                .font(.headline)
                .foregroundStyle(.primary)
            
            if let usgaIndex = HandicapCalculator.calculateUSGAIndex(from: scores, gender: player.gender) {
                let handicap = HandicapCalculator.adjustForTee(
                    usgaIndex: usgaIndex,
                    tee: player.defaultTeeColor,
                    gender: player.gender
                ) ?? 0.0
                let limitedHandicap = min(Int(handicap), 18)
                
                VStack(spacing: 12) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("USGA Index")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Text(String(format: "%.1f", usgaIndex))
                                .font(.title2)
                                .fontWeight(.bold)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing) {
                            Text("\(player.defaultTeeColor.displayName) Tee Handicap")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Text("\(limitedHandicap)")
                                .font(.title2)
                                .fontWeight(.bold)
                        }
                    }
                    
                    HStack {
                        Circle()
                            .fill(player.defaultTeeColor.color)
                            .frame(width: 12, height: 12)
                        Text("Scores Used: \(handicapUsedScores.count)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer()
                    }
                }
            } else {
                Text("Not enough scores for handicap calculation")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(20)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
    
    private var recentScoresSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Recent Scores (Last 20)")
                .font(.headline)
                .foregroundStyle(.primary)
            
            LazyVStack(spacing: 8) {
                ForEach(displayScores) { score in
                    ScoreRowView(
                        score: score,
                        isUsedForHandicap: handicapUsedScores.contains(score.id)
                    )
                }
            }
            
            // Add legend for green dots
            HStack(spacing: 8) {
                Circle()
                    .fill(.green)
                    .frame(width: 12, height: 12)
                Text("Scores used for handicap calculation")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .padding(.top, 12)
        }
        .padding(20)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
    
    private var averageScoreText: String {
        guard !scores.isEmpty else { return "0" }
        let avg = scores.map { $0.score }.reduce(0, +) / scores.count
        return "\(avg)"
    }
    
    // Helper functions
    private func generatePlayerScoreReport(for player: Player, scores: [ScoreEntry]) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .short
        dateFormatter.timeStyle = .none
        
        var report = "🏌️ Golf Score Report\n"
        report += "Generated: \(dateFormatter.string(from: Date()))\n\n"
        
        // Calculate which scores are used for handicap (needed for summary)
        let sortedScores = scores.sorted { $0.date > $1.date }
        let displayScores = Array(sortedScores.prefix(20))
        let handicapUsedScores = getScoresUsedForHandicap(scores: displayScores, gender: player.gender)
        
        // Add summary statistics using all scores
        report += "📈 SUMMARY:\n"
        report += "• Total Scores: \(scores.count)\n"
        if !scores.isEmpty {
            let allScoreValues = scores.map { $0.score }
            let allAvgScore = allScoreValues.reduce(0, +) / allScoreValues.count
            let minScore = allScoreValues.min() ?? 0
            let maxScore = allScoreValues.max() ?? 0
            
            report += "• Average Score (All): \(allAvgScore)\n"
            
            // Add last 20 average if there are 20 or more scores
            if scores.count >= 20 {
                let last20ScoreValues = displayScores.map { $0.score }
                let last20AvgScore = last20ScoreValues.reduce(0, +) / last20ScoreValues.count
                report += "• Average Score (Last 20): \(last20AvgScore)\n"
            }
            
            report += "• Best Score: \(minScore)\n"
            report += "• Worst Score: \(maxScore)\n"
            
            // Add handicap info with number of scores used
            if let usgaIndex = HandicapCalculator.calculateUSGAIndex(from: scores, gender: player.gender) {
                let handicap = HandicapCalculator.adjustForTee(
                    usgaIndex: usgaIndex,
                    tee: player.defaultTeeColor,
                    gender: player.gender
                ) ?? 0.0
                let limitedHandicap = min(Int(handicap), 18)
                
                report += "• USGA Index: \(String(format: "%.1f", usgaIndex))\n"
                report += "• \(player.defaultTeeColor.displayName) Tee Handicap: \(limitedHandicap)\n"
                report += "• Scores Used for Handicap: \(handicapUsedScores.count)\n"
            }
        }
        report += "\n"
        
        // Add individual scores - limit to last 20 for display
        if !displayScores.isEmpty {
            // Player name with handicap and tee color
            var playerHeader = "🏌️ \(player.name)"
            if let usgaIndex = HandicapCalculator.calculateUSGAIndex(from: scores, gender: player.gender) {
                let handicap = HandicapCalculator.adjustForTee(
                    usgaIndex: usgaIndex,
                    tee: player.defaultTeeColor,
                    gender: player.gender
                ) ?? 0.0
                let limitedHandicap = min(Int(handicap), 18)
                playerHeader += " (Handicap: \(limitedHandicap) - \(player.defaultTeeColor.displayName) Tee)"
            }
            report += "\(playerHeader):\n"
            
            // Add column headers
            report += "Date        Score\n"
            
            for score in displayScores {
                let scoreDate = dateFormatter.string(from: score.date)
                let isUsed = handicapUsedScores.contains(score.id)
                
                // Format the line with consistent spacing
                let paddedDate = scoreDate.padding(toLength: 10, withPad: " ", startingAt: 0)
                let paddedScore = String(score.score).padding(toLength: 3, withPad: " ", startingAt: 0)
                
                // Add green dot only for scores used in handicap calculation
                let indicator = isUsed ? " 🟢" : ""
                
                report += "\(paddedDate)  \(paddedScore)\(indicator)\n"
            }
            
            // Add legend for green dot
            report += "\n🟢 = Used for handicap calculation\n"
            
        } else {
            report += "No scores found for \(player.name).\n"
        }
        
        report += "\n🏌️‍♂️ End of Report"
        
        return report
    }
    
    // Helper function to determine which scores are used for handicap calculation
    private func getScoresUsedForHandicap(scores: [ScoreEntry], gender: Gender) -> Set<UUID> {
        guard !scores.isEmpty else { return Set<UUID>() }
        
        // Mirror the handicap calculation logic to identify which scores are used
        let recentScores = Array(scores.sorted { $0.date > $1.date }.prefix(20))
        
        // Calculate differentials with score IDs
        var differentialsWithIDs: [(differential: Double, scoreID: UUID)] = []
        for entry in recentScores {
            let slope = Double(entry.teeColor.slope(for: gender))
            let rating = entry.teeColor.rating(for: gender)
            let diff = (Double(entry.score) - rating) * 113.0 / slope
            differentialsWithIDs.append((differential: diff, scoreID: entry.id))
        }
        
        let count = differentialsWithIDs.count
        guard count > 0 else { return Set<UUID>() }
        
        // Determine number of scores to use per USGA rules (same logic as HandicapCalculator)
        let numToUse: Int
        switch count {
        case 1...5: numToUse = 1
        case 6...8: numToUse = 2
        case 9...11: numToUse = 3
        case 12...14: numToUse = 4
        case 15...16: numToUse = 5
        case 17: numToUse = 6
        case 18: numToUse = 7
        case 19...20: numToUse = 8
        default: numToUse = 8
        }
        
        // Get the IDs of the best (lowest) differentials
        let bestDifferentials = differentialsWithIDs.sorted { $0.differential < $1.differential }.prefix(numToUse)
        return Set(bestDifferentials.map { $0.scoreID })
    }
}

struct ScoreRowView: View {
    let score: ScoreEntry
    let isUsedForHandicap: Bool
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(DateFormatter.mediumDate.string(from: score.date))
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                
                HStack(spacing: 4) {
                    Circle()
                        .fill(score.teeColor.color)
                        .frame(width: 8, height: 8)
                    Text(score.teeColor.displayName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
            
            HStack(spacing: 8) {
                Text("\(score.score)")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
                
                if isUsedForHandicap {
                    Circle()
                        .fill(.green)
                        .frame(width: 8, height: 8)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.quaternary.opacity(0.3), in: RoundedRectangle(cornerRadius: 8))
    }
}

struct ActivityViewController: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Supporting Views

struct PlayerPickerForShareView: View {
    let players: [Player]
    let onPlayerSelected: (Player) -> Void
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            List {
                ForEach(players.sorted { $0.name < $1.name }) { player in
                    Button(action: {
                        onPlayerSelected(player)
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        HStack {
                            Circle()
                                .fill(.blue.gradient)
                                .frame(width: 30, height: 30)
                                .overlay(
                                    Text(String(player.name.prefix(1)).uppercased())
                                        .font(.caption)
                                        .fontWeight(.bold)
                                        .foregroundStyle(.white)
                                )
                            
                            Text(player.name)
                                .foregroundStyle(.primary)
                                .lineLimit(1)
                            
                            Spacer()
                            
                            Text(player.defaultTeeColor.displayName)
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(player.defaultTeeColor.color.opacity(0.2), in: Capsule())
                                .foregroundStyle(player.defaultTeeColor.color)
                        }
                    }
                }
            }
            .navigationTitle("Select Player for Report")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.large)
    }
}

struct PlayerPickerView: View {
    let players: [Player]
    @Binding var selectedPlayer: Player?
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            List {
                Button(action: {
                    selectedPlayer = nil
                    presentationMode.wrappedValue.dismiss()
                }) {
                    HStack {
                        Image(systemName: "person.2.fill")
                            .foregroundStyle(.blue)
                        Text("All Players")
                            .foregroundStyle(.primary)
                        Spacer()
                        if selectedPlayer == nil {
                            Image(systemName: "checkmark")
                                .foregroundStyle(.blue)
                        }
                    }
                }
                
                ForEach(players.sorted { $0.name < $1.name }) { player in
                    Button(action: {
                        selectedPlayer = player
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        HStack {
                            Circle()
                                .fill(.blue.gradient)
                                .frame(width: 30, height: 30)
                                .overlay(
                                    Text(String(player.name.prefix(1)).uppercased())
                                        .font(.caption)
                                        .fontWeight(.bold)
                                        .foregroundStyle(.white)
                                )
                            
                            Text(player.name)
                                .foregroundStyle(.primary)
                                .lineLimit(1)
                            
                            Spacer()
                            
                            if selectedPlayer?.id == player.id {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.blue)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Select Player")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.large)
    }
}

struct ScoreEditView: View {
    let score: ScoreEntry
    @ObservedObject var scoreStore: ScoreStore
    @ObservedObject var playerStore: PlayerStore
    @Environment(\.presentationMode) var presentationMode
    
    @State private var editedScore: String
    @State private var editedDate: Date
    @State private var editedTeeColor: TeeColor
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    init(score: ScoreEntry, scoreStore: ScoreStore, playerStore: PlayerStore) {
        self.score = score
        self.scoreStore = scoreStore
        self.playerStore = playerStore
        _editedScore = State(initialValue: String(score.score))
        _editedDate = State(initialValue: score.date)
        _editedTeeColor = State(initialValue: score.teeColor)
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "pencil.circle.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(.blue.gradient)
                        
                        Text("Edit Score")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        if let player = playerStore.players.first(where: { $0.id == score.playerID }) {
                            Text("for \(player.name)")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }
                    .padding(.top, 20)
                    
                    // Form sections
                    VStack(spacing: 20) {
                        // Score Details Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Score Details")
                                .font(.headline)
                                .foregroundStyle(.primary)
                            
                            VStack(spacing: 16) {
                                // Score field
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Score")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                        .foregroundStyle(.secondary)
                                    
                                    TextField("Enter score", text: $editedScore)
                                        .keyboardType(.numberPad)
                                        .textFieldStyle(.roundedBorder)
                                        .font(.body)
                                }
                                
                                // Date field
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Date")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                        .foregroundStyle(.secondary)
                                    
                                    DatePicker("Round Date",
                                             selection: $editedDate,
                                             displayedComponents: .date)
                                        .datePickerStyle(.compact)
                                }
                            }
                        }
                        .padding(20)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                        
                        // Tee Color Section
                        VStack(alignment: .leading, spacing: 16) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Tee Color")
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                                
                                Text("Select the tee color for this round")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            
                            // Tee color selection
                            HStack(spacing: 20) {
                                ForEach(TeeColor.allCases) { tee in
                                    Button(action: {
                                        editedTeeColor = tee
                                    }) {
                                        VStack(spacing: 8) {
                                            Circle()
                                                .fill(editedTeeColor == tee ? tee.color : Color.clear)
                                                .frame(width: 40, height: 40)
                                                .overlay(
                                                    Circle()
                                                        .stroke(tee.color, lineWidth: 3)
                                                )
                                            
                                            Text(tee.displayName)
                                                .font(.caption)
                                                .fontWeight(editedTeeColor == tee ? .semibold : .regular)
                                                .foregroundStyle(editedTeeColor == tee ? .primary : .secondary)
                                                .lineLimit(1)
                                        }
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .padding(20)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                        
                        // Action buttons
                        VStack(spacing: 12) {
                            // Save button
                            Button(action: saveScore) {
                                HStack {
                                    Image(systemName: "checkmark.circle.fill")
                                    Text("Save Changes")
                                }
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(.blue, in: Capsule())
                            }
                            .disabled(editedScore.isEmpty)
                            .opacity(editedScore.isEmpty ? 0.6 : 1.0)
                            
                            // Delete button
                            Button(action: deleteScore) {
                                HStack {
                                    Image(systemName: "trash.fill")
                                    Text("Delete Score")
                                }
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(.red, in: Capsule())
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer(minLength: 20)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationBarHidden(true)
            .overlay(
                // Custom navigation bar
                VStack {
                    HStack {
                        Button("Cancel") {
                            presentationMode.wrappedValue.dismiss()
                        }
                        .font(.body)
                        .foregroundStyle(.blue)
                        
                        Spacer()
                        
                        Button("Save") {
                            saveScore()
                        }
                        .font(.body)
                        .fontWeight(.semibold)
                        .foregroundStyle(.blue)
                        .disabled(editedScore.isEmpty)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    
                    Spacer()
                }
            )
        }
        .dynamicTypeSize(...DynamicTypeSize.large)
        .alert(alertMessage, isPresented: $showAlert) {
            Button("OK", role: .cancel) { }
        }
    }
    
    private func saveScore() {
        guard let newScore = Int(editedScore), newScore > 0, newScore <= 200 else {
            alertMessage = "Please enter a valid score between 1 and 200."
            showAlert = true
            return
        }
        
        let updatedScore = ScoreEntry(
            id: score.id,
            playerID: score.playerID,
            date: editedDate,
            score: newScore,
            teeColor: editedTeeColor
        )
        
        scoreStore.update(updatedScore)
        presentationMode.wrappedValue.dismiss()
    }
    
    private func deleteScore() {
        scoreStore.delete(score)
        presentationMode.wrappedValue.dismiss()
    }
}

// MARK: - Extensions and Enums

enum ScoreSortOption: CaseIterable {
    case dateNewest, dateOldest, scoreLowest, scoreHighest, playerName
    
    var displayName: String {
        switch self {
        case .dateNewest: return "Date (Newest)"
        case .dateOldest: return "Date (Oldest)"
        case .scoreLowest: return "Score (Lowest)"
        case .scoreHighest: return "Score (Highest)"
        case .playerName: return "Player Name"
        }
    }
}

extension DateFormatter {
    static let compactDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter
    }()
    
    static let mediumDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter
    }()
}
