import SwiftUI

struct ScoreManagementView: View {
    @ObservedObject var scoreStore: ScoreStore
    @ObservedObject var playerStore: PlayerStore
    @Environment(\.presentationMode) var presentationMode
    
    @State private var searchText = ""
    @State private var selectedPlayer: Player?
    @State private var showingPlayerPicker = false
    @State private var sortBy: ScoreSortOption = .dateNewest
    @State private var editingScore: ScoreEntry?
    
    // Date filtering
    @State private var enableDateFilter = false
    @State private var startDate = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
    @State private var endDate = Date()
    
    private var filteredScores: [ScoreEntry] {
        var scores = scoreStore.scores
        
        // Filter by selected player
        if let selectedPlayer = selectedPlayer {
            scores = scores.filter { $0.playerID == selectedPlayer.id }
        }
        
        // Filter by date range
        if enableDateFilter {
            scores = scores.filter { score in
                score.date >= Calendar.current.startOfDay(for: startDate) &&
                score.date <= Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: endDate)) ?? endDate
            }
        }
        
        // Filter by search text (player name)
        if !searchText.isEmpty {
            scores = scores.filter { score in
                if let player = playerStore.players.first(where: { $0.id == score.playerID }) {
                    return player.name.localizedCaseInsensitiveContains(searchText)
                }
                return false
            }
        }
        
        // Sort scores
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
                let player1 = playerStore.players.first { $0.id == score1.playerID }?.name ?? ""
                let player2 = playerStore.players.first { $0.id == score2.playerID }?.name ?? ""
                return player1 < player2
            }
        }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header Section
                VStack(spacing: 8) {
                    Image(systemName: "list.bullet.clipboard.fill")
                        .font(.system(size: 50))
                        .foregroundStyle(.purple.gradient)
                    
                    Text("Score Management")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)
                    
                    Text("View and edit all scores")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 20)
                .padding(.horizontal)
                
                // Stats Overview
                HStack(spacing: 16) {
                    StatCard(
                        title: "Total Scores",
                        value: "\(filteredScores.count)",
                        icon: "chart.line.uptrend.xyaxis",
                        color: .green
                    )
                    
                    StatCard(
                        title: "Avg Score",
                        value: averageScoreText,
                        icon: "target",
                        color: .orange
                    )
                }
                .padding(.horizontal)
                
                // Filter and Search Controls
                VStack(spacing: 16) {
                    // Search bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(.secondary)
                        TextField("Search by player name...", text: $searchText)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(.regularMaterial, in: Capsule())
                    
                    // Filter controls
                    VStack(spacing: 12) {
                        // Player and Sort row
                        HStack(spacing: 12) {
                            // Player filter
                            Button(action: { showingPlayerPicker = true }) {
                                HStack(spacing: 8) {
                                    Image(systemName: "person.circle")
                                        .font(.body)
                                    Text(selectedPlayer?.name ?? "All Players")
                                        .lineLimit(1)
                                    Image(systemName: "chevron.down")
                                        .font(.caption)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                                .foregroundStyle(.primary)
                            }
                            
                            // Clear player filter
                            if selectedPlayer != nil {
                                Button(action: { selectedPlayer = nil }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundStyle(.secondary)
                                }
                            }
                            
                            Spacer()
                            
                            // Sort picker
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
                                HStack(spacing: 6) {
                                    Image(systemName: "arrow.up.arrow.down")
                                    Text("Sort")
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                                .foregroundStyle(.primary)
                            }
                        }
                        
                        // Date filter section
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Toggle("Filter by Date Range", isOn: $enableDateFilter)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                            }
                            
                            if enableDateFilter {
                                VStack(spacing: 8) {
                                    HStack(spacing: 12) {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("From")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                            DatePicker("Start Date",
                                                     selection: $startDate,
                                                     displayedComponents: .date)
                                                .labelsHidden()
                                                .datePickerStyle(.compact)
                                        }
                                        
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("To")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                            DatePicker("End Date",
                                                     selection: $endDate,
                                                     displayedComponents: .date)
                                                .labelsHidden()
                                                .datePickerStyle(.compact)
                                        }
                                    }
                                    
                                    // Quick date range buttons
                                    HStack(spacing: 8) {
                                        Button("Last Week") {
                                            startDate = Calendar.current.date(byAdding: .weekOfYear, value: -1, to: Date()) ?? Date()
                                            endDate = Date()
                                        }
                                        .buttonStyle(.bordered)
                                        .controlSize(.small)
                                        
                                        Button("Last Month") {
                                            startDate = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
                                            endDate = Date()
                                        }
                                        .buttonStyle(.bordered)
                                        .controlSize(.small)
                                        
                                        Button("Last 3 Months") {
                                            startDate = Calendar.current.date(byAdding: .month, value: -3, to: Date()) ?? Date()
                                            endDate = Date()
                                        }
                                        .buttonStyle(.bordered)
                                        .controlSize(.small)
                                        
                                        Spacer()
                                    }
                                }
                                .padding(12)
                                .background(.tertiary.opacity(0.3), in: RoundedRectangle(cornerRadius: 8))
                            }
                        }
                        .padding(12)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding(.horizontal)
                
                // Scores List
                if filteredScores.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "tray")
                            .font(.system(size: 40))
                            .foregroundStyle(.secondary)
                        
                        Text("No Scores Found")
                            .font(.headline)
                            .foregroundStyle(.primary)
                        
                        Text(searchText.isEmpty && selectedPlayer == nil && !enableDateFilter ?
                             "No scores have been recorded yet" :
                             "Try adjusting your search or filters")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.vertical, 40)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredScores) { score in
                            ScoreCard(
                                score: score,
                                player: playerStore.players.first { $0.id == score.playerID },
                                onEdit: { editingScore = score }
                            )
                        }
                    }
                    .padding(.horizontal)
                }
                
                Spacer(minLength: 20)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationBarHidden(true)
        .safeAreaInset(edge: .top) {
            // Custom navigation bar
            HStack {
                Button(action: {
                    presentationMode.wrappedValue.dismiss()
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "chevron.left")
                            .font(.body)
                        Text("Home")
                            .font(.body)
                    }
                    .foregroundStyle(.blue)
                }
                
                Spacer()
                
                Text("Score Management")
                    .font(.headline)
                    .foregroundStyle(.primary)
                
                Spacer()
                
                // Placeholder for symmetry
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left")
                        .font(.body)
                    Text("Home")
                        .font(.body)
                }
                .opacity(0)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(.regularMaterial)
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
}

// MARK: - Supporting Views

struct ScoreCard: View {
    let score: ScoreEntry
    let player: Player?
    let onEdit: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            // Score display
            VStack(spacing: 4) {
                Text("\(score.score)")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundStyle(.primary)
                
                Text("Score")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(width: 60)
            
            // Player and round info
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text(player?.name ?? "Unknown Player")
                        .font(.headline)
                        .foregroundStyle(.primary)
                    
                    if let player = player {
                        Circle()
                            .fill(player.defaultTeeColor.color)
                            .frame(width: 14, height: 14)
                            .overlay(
                                Circle()
                                    .stroke(.secondary, lineWidth: 1)
                            )
                    }
                }
                
                HStack(spacing: 12) {
                    Text(DateFormatter.mediumDate.string(from: score.date))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    Text("•")
                        .foregroundStyle(.secondary)
                    
                    HStack(spacing: 4) {
                        Circle()
                            .fill(score.teeColor.color)
                            .frame(width: 12, height: 12)
                            .overlay(
                                Circle()
                                    .stroke(.secondary, lineWidth: 1)
                            )
                        
                        Text(score.teeColor.displayName)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            
            Spacer()
            
            // Edit button
            Button(action: onEdit) {
                Image(systemName: "pencil")
                    .font(.title3)
                    .foregroundStyle(.blue)
                    .padding(8)
                    .background(.blue.opacity(0.1), in: Circle())
            }
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(.quaternary, lineWidth: 0.5)
        )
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
    static let searchDate: DateFormatter = {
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
