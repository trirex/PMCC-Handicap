import SwiftUI

struct BatchScoreEntryView: View {
    @ObservedObject var playerStore: PlayerStore
    @ObservedObject var scoreStore: ScoreStore
    @Environment(\.presentationMode) var presentationMode
    
    @State private var date = Date()
    @State private var playerScores: [UUID: String] = [:]
    @State private var playerTeeColors: [UUID: TeeColor] = [:]
    @State private var selectedPlayers: Set<UUID> = []
    
    // Validation states
    @State private var showSaveConfirmation = false
    @State private var showValidationAlert = false
    @State private var validationMessages: [String] = []
    @State private var saveProgress: Double = 0.0
    @State private var isSaving = false
    
    // Filter and search
    @State private var searchText = ""
    @State private var showOnlySelected = false
    
    // Keyboard and focus management
    @FocusState private var focusedPlayerID: UUID?
    @State private var keyboardHeight: CGFloat = 0
    
    private var filteredPlayers: [Player] {
        let filtered = playerStore.players.filter { player in
            searchText.isEmpty || player.name.localizedCaseInsensitiveContains(searchText)
        }
        
        if showOnlySelected {
            return filtered.filter { selectedPlayers.contains($0.id) }
        }
        
        return filtered.sorted { $0.name < $1.name }
    }
    
    private var validScores: [(Player, Int, TeeColor)] {
        selectedPlayers.compactMap { playerID in
            guard let player = playerStore.players.first(where: { $0.id == playerID }),
                  let scoreText = playerScores[playerID],
                  let score = Int(scoreText) else { return nil }
            let teeColor = playerTeeColors[playerID] ?? player.defaultTeeColor
            return (player, score, teeColor)
        }
    }
    
    var body: some View {
        NavigationView {
            GeometryReader { geometry in
                VStack(spacing: 0) {
                    // Header section - only show when keyboard is not visible
                    if keyboardHeight == 0 {
                        headerSection
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }
                    
                    // Player selection and score entry
                    playerScoreSection
                    
                    // Save section - stick to bottom above keyboard
                    if keyboardHeight == 0 {
                        saveSection
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .safeAreaInset(edge: .bottom) {
                    // Custom keyboard toolbar when keyboard is visible
                    if keyboardHeight > 0 {
                        keyboardToolbar
                            .background(.regularMaterial)
                    }
                }
            }
            .navigationTitle(keyboardHeight > 0 ? "Score Entry" : "Batch Entry")
            .navigationBarTitleDisplayMode(keyboardHeight > 0 ? .inline : .large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                if keyboardHeight == 0 {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Clear All") {
                            clearAll()
                        }
                        .disabled(selectedPlayers.isEmpty)
                    }
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { notification in
                withAnimation(.easeInOut(duration: 0.3)) {
                    keyboardHeight = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue.height ?? 0
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
                withAnimation(.easeInOut(duration: 0.3)) {
                    keyboardHeight = 0
                }
            }
            .alert("Score Validation", isPresented: $showValidationAlert) {
                Button("Review", role: .cancel) { }
                Button("Save All Anyway") {
                    saveAllScores()
                }
            } message: {
                Text(validationMessages.joined(separator: "\n"))
            }
            .alert("Scores Saved Successfully!", isPresented: $showSaveConfirmation) {
                Button("Done") {
                    presentationMode.wrappedValue.dismiss()
                }
                Button("Enter Another Round") {
                    clearAll()
                }
            } message: {
                Text("Saved \(validScores.count) scores for \(DateFormatter.mediumDate.string(from: date))")
            }
        }
    }
    
    // MARK: - Keyboard Toolbar
    
    private var keyboardToolbar: some View {
        HStack(spacing: 16) {
            // Cancel button
            Button("Cancel") {
                clearAll()
                focusedPlayerID = nil
            }
            .foregroundStyle(.red)
            .fontWeight(.medium)
            
            Spacer()
            
            // Save button with dynamic text
            Button(action: {
                focusedPlayerID = nil
                if validScores.count > 0 {
                    validateAndSave()
                }
            }) {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.circle.fill")
                    Text(saveButtonText)
                }
                .foregroundStyle(.white)
                .fontWeight(.semibold)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                validScores.isEmpty ?
                    AnyShapeStyle(.secondary) :
                    AnyShapeStyle(Color.blue),
                in: Capsule()
            )
            .disabled(validScores.isEmpty)
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
    }
    
    private var saveButtonText: String {
        let count = validScores.count
        if count == 0 {
            return "No Scores"
        } else if count == 1 {
            return "Save 1 Score"
        } else {
            return "Save \(count) Scores"
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: 16) {
            VStack(spacing: 12) {
                DatePicker("Round Date", selection: $date, displayedComponents: .date)
                    .datePickerStyle(.compact)
                
                Text("Tap colored circles to change individual tee colors")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal)
            
            HStack(spacing: 20) {
                StatChip(
                    title: "Players",
                    value: "\(selectedPlayers.count)",
                    color: .blue
                )
                
                StatChip(
                    title: "Complete",
                    value: "\(validScores.count)",
                    color: .green
                )
                
                StatChip(
                    title: "Avg Score",
                    value: averageScoreText,
                    color: .orange
                )
            }
            .padding(.horizontal)
        }
        .padding(.vertical)
        .background(.regularMaterial)
    }
    
    // MARK: - Player Score Section
    
    private var playerScoreSection: some View {
        VStack(spacing: 0) {
            // Search and filter controls - compact when keyboard is visible
            HStack {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                    TextField("Search players...", text: $searchText)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, keyboardHeight > 0 ? 6 : 8)
                .background(.thinMaterial, in: Capsule())
                
                Button(action: { showOnlySelected.toggle() }) {
                    Image(systemName: showOnlySelected ? "line.horizontal.3.decrease.circle.fill" : "line.horizontal.3.decrease.circle")
                        .foregroundStyle(showOnlySelected ? .blue : .secondary)
                }
            }
            .padding(.horizontal)
            .padding(.bottom, keyboardHeight > 0 ? 4 : 8)
            
            // Player list with better keyboard handling
            List {
                Section {
                    ForEach(filteredPlayers) { player in
                        PlayerScoreRow(
                            player: player,
                            isSelected: selectedPlayers.contains(player.id),
                            scoreText: Binding(
                                get: { playerScores[player.id] ?? "" },
                                set: { playerScores[player.id] = $0 }
                            ),
                            selectedTeeColor: Binding(
                                get: { playerTeeColors[player.id] ?? player.defaultTeeColor },
                                set: { playerTeeColors[player.id] = $0 }
                            ),
                            onSelectionToggle: {
                                togglePlayerSelection(player.id)
                            },
                            isFocused: focusedPlayerID == player.id,
                            onFocus: {
                                focusedPlayerID = player.id
                            }
                        )
                        .id(player.id) // Important for ScrollViewReader
                    }
                } header: {
                    if showOnlySelected {
                        Text("Selected Players (\(selectedPlayers.count))")
                    } else {
                        Text("All Players")
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollDismissesKeyboard(.interactively)
        }
    }
    
    // MARK: - Save Section
    
    private var saveSection: some View {
        VStack(spacing: 12) {
            if isSaving {
                VStack(spacing: 8) {
                    ProgressView(value: saveProgress)
                        .progressViewStyle(LinearProgressViewStyle())
                    Text("Saving scores...")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal)
            }
            
            Button(action: validateAndSave) {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                    Text("Save \(validScores.count) Scores")
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    validScores.isEmpty ?
                        AnyShapeStyle(.secondary) :
                        AnyShapeStyle(Color.blue),
                    in: Capsule()
                )
                .foregroundStyle(.white)
                .font(.headline)
            }
            .disabled(validScores.isEmpty || isSaving)
            .padding(.horizontal)
        }
        .padding(.vertical)
        .background(.regularMaterial)
    }
    

    // MARK: - Helper Methods
    
    private var averageScoreText: String {
        let scores = validScores.map { $0.1 }
        guard !scores.isEmpty else { return "—" }
        let avg = scores.reduce(0, +) / scores.count
        return "\(avg)"
    }
    
    private func togglePlayerSelection(_ playerID: UUID) {
        if selectedPlayers.contains(playerID) {
            selectedPlayers.remove(playerID)
            playerScores.removeValue(forKey: playerID)
            playerTeeColors.removeValue(forKey: playerID)
            if focusedPlayerID == playerID {
                focusedPlayerID = nil
            }
        } else {
            selectedPlayers.insert(playerID)
        }
    }
    
    private func clearAll() {
        selectedPlayers.removeAll()
        playerScores.removeAll()
        playerTeeColors.removeAll()
        searchText = ""
        showOnlySelected = false
        focusedPlayerID = nil
    }
    
    private func validateAndSave() {
        focusedPlayerID = nil // Dismiss keyboard first
        
        var warnings: [String] = []
        
        for (player, score, _) in validScores {
            if score < 65 {
                warnings.append("• \(player.name): \(score) (Extremely low)")
            } else if score < 72 {
                warnings.append("• \(player.name): \(score) (Under par)")
            } else if score > 120 {
                warnings.append("• \(player.name): \(score) (Extremely high)")
            } else if score > 100 {
                warnings.append("• \(player.name): \(score) (High score)")
            }
        }
        
        if warnings.isEmpty {
            saveAllScores()
        } else {
            validationMessages = ["The following scores seem unusual:"] + warnings + ["", "Would you like to save them anyway?"]
            showValidationAlert = true
        }
    }
    
    private func saveAllScores() {
        isSaving = true
        saveProgress = 0.0
        
        let scores = validScores
        let totalScores = Double(scores.count)
        
        DispatchQueue.main.async {
            for (index, (player, score, teeColor)) in scores.enumerated() {
                let newScore = ScoreEntry(
                    playerID: player.id,
                    date: self.date,
                    score: score,
                    teeColor: teeColor
                )
                
                self.scoreStore.add(newScore)
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    self.saveProgress = Double(index + 1) / totalScores
                    
                    if index == scores.count - 1 {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                            self.isSaving = false
                            self.showSaveConfirmation = true
                            
                            let impactFeedback = UIImpactFeedbackGenerator(style: .heavy)
                            impactFeedback.impactOccurred()
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Supporting Views

struct PlayerScoreRow: View {
    let player: Player
    let isSelected: Bool
    @Binding var scoreText: String
    @Binding var selectedTeeColor: TeeColor
    let onSelectionToggle: () -> Void
    let isFocused: Bool
    let onFocus: () -> Void
    
    @FocusState private var isTextFieldFocused: Bool
    
    private var scoreValidation: ScoreValidation {
        guard let score = Int(scoreText) else { return .normal }
        
        switch score {
        case ...64: return .extreme
        case 65...71: return .unusual
        case 72...100: return .normal
        case 101...120: return .unusual
        case 121...: return .extreme
        default: return .normal
        }
    }
    
    var body: some View {
        HStack {
            // Selection checkbox
            Button(action: onSelectionToggle) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? .blue : .secondary)
                    .font(.title3)
            }
            .buttonStyle(PlainButtonStyle())
            
            // Player info
            VStack(alignment: .leading, spacing: 2) {
                Text(player.name)
                    .font(.headline)
                    .foregroundStyle(.primary)
                
                Text("Default: \(player.defaultTeeColor.displayName)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            // Tee color selection circles
            if isSelected {
                HStack(spacing: 6) {
                    ForEach(TeeColor.allCases) { tee in
                        Button(action: {
                            selectedTeeColor = tee
                        }) {
                            Circle()
                                .fill(selectedTeeColor == tee ? tee.color : Color.clear)
                                .frame(width: 20, height: 20)
                                .overlay(
                                    Circle()
                                        .stroke(tee.color, lineWidth: 2)
                                )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
            
            // Score input with better focus handling
            HStack(spacing: 8) {
                TextField("Score", text: $scoreText)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 60)
                    .disabled(!isSelected)
                    .focused($isTextFieldFocused)
                    .onChange(of: isFocused) { _, focused in
                        if focused && isSelected {
                            isTextFieldFocused = true
                        } else if !focused {
                            isTextFieldFocused = false
                        }
                    }
                    .onTapGesture {
                        if isSelected {
                            onFocus()
                        }
                    }
                
                if !scoreText.isEmpty, Int(scoreText) != nil {
                    scoreIndicator
                }
            }
        }
        .opacity(isSelected ? 1.0 : 0.6)
        .background(isFocused && isSelected ? Color.blue.opacity(0.1) : Color.clear)
        .cornerRadius(8)
    }
    
    @ViewBuilder
    private var scoreIndicator: some View {
        switch scoreValidation {
        case .normal:
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
        case .unusual:
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
        case .extreme:
            Image(systemName: "exclamationmark.circle.fill")
                .foregroundStyle(.red)
        }
    }
}

struct StatChip: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(color)
            
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(minWidth: 60)
    }
}

// MARK: - Extensions

extension TeeColor {
    var color: Color {
        switch self {
        case .red: return .red
        case .gold: return .yellow
        case .white: return .gray
        case .blue: return .blue
        }
    }
}

enum ScoreValidation {
    case normal, unusual, extreme
}
