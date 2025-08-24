import SwiftUI

struct PlayerListView: View {
    @ObservedObject var playerStore: PlayerStore
    @Environment(\.presentationMode) var presentationMode
    @State private var name = ""
    @State private var age = ""
    @State private var selectedTee = TeeColor.white
    @State private var selectedGender = Gender.male
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var showingAddPlayer = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header Section
                VStack(spacing: 8) {
                    Image(systemName: "person.2.fill")
                        .font(.system(size: 50))
                        .foregroundStyle(.blue.gradient)
                    
                    Text("Players")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)
                    
                    Text("Manage player profiles")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 20)
                .padding(.horizontal)
                
                // Stats
                HStack(spacing: 16) {
                    StatCard(
                        title: "Total Players",
                        value: "\(playerStore.players.count)",
                        icon: "person.2.fill",
                        color: .blue
                    )
                    
                    StatCard(
                        title: "Avg Age",
                        value: averageAgeText,
                        icon: "calendar",
                        color: .green
                    )
                }
                .padding(.horizontal)
                
                // Add Player Button
                Button(action: { showingAddPlayer = true }) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                        Text("Add New Player")
                            .font(.headline)
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(.blue, in: Capsule())
                }
                .padding(.horizontal)
                
                // Players List
                if playerStore.players.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "person.badge.plus")
                            .font(.system(size: 40))
                            .foregroundStyle(.secondary)
                        
                        Text("No Players Yet")
                            .font(.headline)
                            .foregroundStyle(.primary)
                        
                        Text("Add your first player to get started")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.vertical, 40)
                } else {
                    VStack(spacing: 12) {
                        ForEach(playerStore.players.sorted(by: { $0.name < $1.name })) { player in
                            NavigationLink(destination: PlayerEditView(player: player, playerStore: playerStore)) {
                                PlayerCard(player: player)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                        .onDelete(perform: deletePlayer)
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
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(.regularMaterial)
        }
        .sheet(isPresented: $showingAddPlayer) {
            AddPlayerView(playerStore: playerStore)
        }
        .alert(alertMessage, isPresented: $showAlert) {
            Button("OK", role: .cancel) { }
        }
    }
    
    private var averageAgeText: String {
        guard !playerStore.players.isEmpty else { return "0" }
        let avg = playerStore.players.map { $0.age }.reduce(0, +) / playerStore.players.count
        return "\(avg)"
    }
    
    private func deletePlayer(at offsets: IndexSet) {
        let sortedPlayers = playerStore.players.sorted(by: { $0.name < $1.name })
        for index in offsets {
            if let playerIndex = playerStore.players.firstIndex(where: { $0.id == sortedPlayers[index].id }) {
                playerStore.players.remove(at: playerIndex)
            }
        }
        playerStore.save()
    }
}

// MARK: - Supporting Views

struct PlayerCard: View {
    let player: Player
    
    var body: some View {
        HStack(spacing: 16) {
            // Avatar
            Circle()
                .fill(.blue.gradient)
                .frame(width: 50, height: 50)
                .overlay(
                    Text(String(player.name.prefix(1)).uppercased())
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                )
            
            // Player info
            VStack(alignment: .leading, spacing: 4) {
                Text(player.name)
                    .font(.headline)
                    .foregroundStyle(.primary)
                
                HStack(spacing: 12) {
                    Text("Age \(player.age)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    Text("•")
                        .foregroundStyle(.secondary)
                    
                    Text(player.gender.displayName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                HStack(spacing: 8) {
                    Text("Default Tee:")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    Circle()
                        .fill(player.defaultTeeColor.color)
                        .frame(width: 12, height: 12)
                        .overlay(
                            Circle()
                                .stroke(.secondary, lineWidth: 1)
                        )
                    
                    Text(player.defaultTeeColor.displayName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
            
            // Arrow
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(.quaternary, lineWidth: 0.5)
        )
    }
}

struct AddPlayerView: View {
    @ObservedObject var playerStore: PlayerStore
    @Environment(\.presentationMode) var presentationMode
    
    @State private var name = ""
    @State private var age = ""
    @State private var selectedTee = TeeColor.white
    @State private var selectedGender = Gender.male
    @State private var showAlert = false
    @State private var alertMessage = ""

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "person.badge.plus")
                            .font(.system(size: 60))
                            .foregroundStyle(.blue.gradient)
                        
                        Text("Add New Player")
                            .font(.title2)
                            .fontWeight(.bold)
                    }
                    .padding(.top, 20)
                    
                    // Form sections
                    VStack(spacing: 20) {
                        // Player Details Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Player Details")
                                .font(.headline)
                                .foregroundStyle(.primary)
                            
                            VStack(spacing: 16) {
                                // Name field
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Name")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                        .foregroundStyle(.secondary)
                                    
                                    TextField("Enter player name", text: $name)
                                        .textFieldStyle(.roundedBorder)
                                        .font(.body)
                                }
                                
                                // Age field
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Age")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                        .foregroundStyle(.secondary)
                                    
                                    TextField("Enter age", text: $age)
                                        .keyboardType(.numberPad)
                                        .textFieldStyle(.roundedBorder)
                                        .font(.body)
                                }
                                
                                // Gender picker
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Gender")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                        .foregroundStyle(.secondary)
                                    
                                    Picker("Gender", selection: $selectedGender) {
                                        ForEach(Gender.allCases) { gender in
                                            Text(gender.displayName).tag(gender)
                                        }
                                    }
                                    .pickerStyle(.segmented)
                                }
                            }
                        }
                        .padding(20)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                        
                        // Tee Color Section
                        VStack(alignment: .leading, spacing: 16) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Default Tee Color")
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                                
                                Text("Select preferred tee color")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            
                            // Tee color selection
                            HStack(spacing: 20) {
                                ForEach(TeeColor.allCases) { tee in
                                    Button(action: {
                                        selectedTee = tee
                                    }) {
                                        VStack(spacing: 8) {
                                            Circle()
                                                .fill(selectedTee == tee ? tee.color : Color.clear)
                                                .frame(width: 40, height: 40)
                                                .overlay(
                                                    Circle()
                                                        .stroke(tee.color, lineWidth: 3)
                                                )
                                            
                                            Text(tee.displayName)
                                                .font(.caption)
                                                .fontWeight(selectedTee == tee ? .semibold : .regular)
                                                .foregroundStyle(selectedTee == tee ? .primary : .secondary)
                                        }
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .padding(20)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                        
                        // Add button
                        Button(action: addPlayer) {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                Text("Add Player")
                            }
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(.blue, in: Capsule())
                        }
                        .disabled(name.isEmpty || age.isEmpty)
                        .opacity(name.isEmpty || age.isEmpty ? 0.6 : 1.0)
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
                        
                        Button("Add") {
                            addPlayer()
                        }
                        .font(.body)
                        .fontWeight(.semibold)
                        .foregroundStyle(.blue)
                        .disabled(name.isEmpty || age.isEmpty)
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

    private func addPlayer() {
        // Validate name
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            alertMessage = "Player name cannot be empty."
            showAlert = true
            return
        }
        
        // Validate age
        guard let ageInt = Int(age), ageInt > 0, ageInt <= 120 else {
            alertMessage = "Please enter a valid age between 1 and 120."
            showAlert = true
            return
        }
        
        // Check for duplicate names
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if playerStore.players.contains(where: { $0.name.lowercased() == trimmedName.lowercased() }) {
            alertMessage = "A player with this name already exists. Please choose a different name."
            showAlert = true
            return
        }

        let newPlayer = Player(name: trimmedName, age: ageInt, gender: selectedGender, defaultTeeColor: selectedTee)
        playerStore.add(newPlayer)
        presentationMode.wrappedValue.dismiss()
    }
}
