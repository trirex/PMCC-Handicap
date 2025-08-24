import SwiftUI

struct PlayerEditView: View {
    @Environment(\.presentationMode) var presentationMode
    
    @State private var name: String
    @State private var age: String
    @State private var selectedGender: Gender
    @State private var selectedTee: TeeColor
    @State private var showAlert = false
    @State private var alertMessage = ""
    @ObservedObject var playerStore: PlayerStore
    
    let player: Player
    
    init(player: Player, playerStore: PlayerStore) {
        self.player = player
        self.playerStore = playerStore
        _name = State(initialValue: player.name)
        _age = State(initialValue: String(player.age))
        _selectedGender = State(initialValue: player.gender)
        _selectedTee = State(initialValue: player.defaultTeeColor)
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(.blue.gradient)
                        
                        Text("Edit Player")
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
                                
                                Text("Select your preferred tee color")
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
                        
                        // Save button
                        Button(action: save) {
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
                        
                        Button("Save") {
                            save()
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
    
    private func save() {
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
        if playerStore.players.contains(where: { $0.name.lowercased() == trimmedName.lowercased() && $0.id != player.id }) {
            alertMessage = "A player with this name already exists. Please choose a different name."
            showAlert = true
            return
        }
        
        let updated = Player(
            id: player.id,
            name: trimmedName,
            age: ageInt,
            gender: selectedGender,
            defaultTeeColor: selectedTee
        )
        
        playerStore.update(updated)
        presentationMode.wrappedValue.dismiss()
    }
}
