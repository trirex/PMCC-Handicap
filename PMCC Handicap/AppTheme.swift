import SwiftUI

// MARK: - App Constants

struct AppConstants {
    static let version = "0.11 (Beta)"
    static let clubName = "PMCC"
}

// MARK: - Theme Management

enum AppTheme: String, CaseIterable {
    case system = "system"
    case light = "light"
    case dark = "dark"
    
    var displayName: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }
    
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

class ThemeManager: ObservableObject {
    @Published var currentTheme: AppTheme {
        didSet {
            UserDefaults.standard.set(currentTheme.rawValue, forKey: "selectedTheme")
        }
    }
    
    init() {
        let savedTheme = UserDefaults.standard.string(forKey: "selectedTheme") ?? AppTheme.system.rawValue
        self.currentTheme = AppTheme(rawValue: savedTheme) ?? .system
    }
}

// MARK: - Settings View

struct SettingsView: View {
    @ObservedObject var playerStore: PlayerStore
    @ObservedObject var scoreStore: ScoreStore
    @ObservedObject var themeManager: ThemeManager
    @Environment(\.presentationMode) var presentationMode
    
    @State private var showingDataManagement = false
    @State private var showingDeleteConfirmation = false
    @State private var showingAbout = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 0) {
                    // Theme Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Display")
                            .font(.headline)
                            .foregroundStyle(.primary)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Appearance")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundStyle(.secondary)
                            
                            Picker("Theme", selection: $themeManager.currentTheme) {
                                ForEach(AppTheme.allCases, id: \.self) { theme in
                                    HStack {
                                        Image(systemName: themeIcon(for: theme))
                                        Text(theme.displayName)
                                    }
                                    .tag(theme)
                                }
                            }
                            .pickerStyle(.segmented)
                        }
                    }
                    .padding(20)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    
                    // Data Management Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Data")
                            .font(.headline)
                            .foregroundStyle(.primary)
                        
                        VStack(spacing: 12) {
                            Button(action: { showingDataManagement = true }) {
                                HStack {
                                    Image(systemName: "arrow.up.arrow.down.circle")
                                        .foregroundStyle(.purple)
                                        .font(.title3)
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Data Management")
                                            .foregroundStyle(.primary)
                                        Text("Import and export club data")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                        .foregroundStyle(.tertiary)
                                }
                            }
                            
                            Divider()
                            
                            Button(action: { showingDeleteConfirmation = true }) {
                                HStack {
                                    Image(systemName: "trash.circle")
                                        .foregroundStyle(.red)
                                        .font(.title3)
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Clear All Data")
                                            .foregroundStyle(.red)
                                        Text("Delete all players and scores")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    
                                    Spacer()
                                }
                            }
                        }
                    }
                    .padding(20)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    
                    // Statistics Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Statistics")
                            .font(.headline)
                            .foregroundStyle(.primary)
                        
                        VStack(spacing: 8) {
                            StatRow(label: "Total Players", value: "\(playerStore.players.count)")
                            StatRow(label: "Total Scores", value: "\(scoreStore.scores.count)")
                            StatRow(label: "Average Score", value: averageScoreText)
                            if let oldestScore = oldestScoreDate {
                                StatRow(label: "Oldest Score", value: DateFormatter.mediumDate.string(from: oldestScore))
                            }
                            if let newestScore = newestScoreDate {
                                StatRow(label: "Newest Score", value: DateFormatter.mediumDate.string(from: newestScore))
                            }
                        }
                    }
                    .padding(20)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    
                    // App Information Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("About")
                            .font(.headline)
                            .foregroundStyle(.primary)
                        
                        VStack(spacing: 12) {
                            HStack {
                                Image(systemName: "info.circle")
                                    .foregroundStyle(.blue)
                                    .font(.title3)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("App Version")
                                        .foregroundStyle(.primary)
                                    Text(AppConstants.version)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                
                                Spacer()
                            }
                            
                            Divider()
                            
                            Button(action: { showingAbout = true }) {
                                HStack {
                                    Image(systemName: "questionmark.circle")
                                        .foregroundStyle(.green)
                                        .font(.title3)
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("About PMCC Handicap")
                                            .foregroundStyle(.primary)
                                        Text("Learn more about the app")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                        .foregroundStyle(.tertiary)
                                }
                            }
                        }
                    }
                    .padding(20)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    
                    // Bottom padding
                    Spacer(minLength: 100)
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
                    
                    Text("Settings")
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
        }
        .sheet(isPresented: $showingDataManagement) {
            DataImportView(playerStore: playerStore, scoreStore: scoreStore)
        }
        .sheet(isPresented: $showingAbout) {
            AboutView()
        }
        .alert("Clear All Data?", isPresented: $showingDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete All", role: .destructive) {
                clearAllData()
            }
        } message: {
            Text("This will permanently delete all players and scores. This action cannot be undone.")
        }
    }
    
    private func themeIcon(for theme: AppTheme) -> String {
        switch theme {
        case .system: return "gear"
        case .light: return "sun.max"
        case .dark: return "moon"
        }
    }
    
    private var averageScoreText: String {
        guard !scoreStore.scores.isEmpty else { return "0" }
        let avg = scoreStore.scores.map { $0.score }.reduce(0, +) / scoreStore.scores.count
        return "\(avg)"
    }
    
    private var oldestScoreDate: Date? {
        scoreStore.scores.min(by: { $0.date < $1.date })?.date
    }
    
    private var newestScoreDate: Date? {
        scoreStore.scores.max(by: { $0.date < $1.date })?.date
    }
    
    private func clearAllData() {
        // Clear players
        playerStore.players.removeAll()
        playerStore.save()
        
        // Clear scores
        scoreStore.scores.removeAll()
        scoreStore.save()
    }
}

// MARK: - Supporting Views

struct StatRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundStyle(.primary)
            Spacer()
            Text(value)
                .foregroundStyle(.secondary)
                .fontWeight(.medium)
        }
    }
}

struct AboutView: View {
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 16) {
                        Image(systemName: "figure.golf")
                            .font(.system(size: 80))
                            .foregroundStyle(.green.gradient)
                        
                        Text("PMCC Handicap")
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("Version \(AppConstants.version)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 40)
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text("About This App")
                            .font(.headline)
                        
                        Text("PMCC Handicap is designed to help golf clubs track player scores and calculate handicaps according to USGA standards. The app provides comprehensive score management, handicap calculation, and data sharing capabilities.")
                            .font(.body)
                            .foregroundStyle(.secondary)
                        
                        Text("Features:")
                            .font(.headline)
                            .padding(.top)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            FeatureRow(text: "Player profile management")
                            FeatureRow(text: "Score entry and editing")
                            FeatureRow(text: "USGA handicap calculations")
                            FeatureRow(text: "Multiple tee color support")
                            FeatureRow(text: "Data import and export")
                            FeatureRow(text: "Comprehensive reporting")
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer(minLength: 40)
                }
            }
            .navigationTitle("About")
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

struct FeatureRow: View {
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
                .font(.caption)
                .padding(.top, 2)
            
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}

