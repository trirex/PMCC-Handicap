import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @StateObject private var playerStore = PlayerStore()
    @StateObject private var scoreStore = ScoreStore()
    @StateObject private var themeManager = ThemeManager()
    @State private var showScoreEntry = false
    @State private var showSettings = false
    @Environment(\.dynamicTypeSize) var dynamicTypeSize

    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: adaptiveMainSpacing) {
                    // Header Section with Settings Button
                    VStack(spacing: 8) {
                        HStack {
                            Spacer()
                            
                            Button(action: { showSettings = true }) {
                                Image(systemName: "gear")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(.primary)
                                    .padding(8)
                                    .background(.regularMaterial, in: Circle())
                                    .overlay(
                                        Circle()
                                            .stroke(.quaternary, lineWidth: 1)
                                    )
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 8)
                        
                        Image(systemName: "figure.golf")
                            .font(.system(size: adaptiveHeaderIconSize))
                            .foregroundStyle(.green.gradient)
                        
                        Text("PMCC Handicap")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                            .minimumScaleFactor(0.7)
                            .lineLimit(2)
                            .multilineTextAlignment(.center)
                        
                        Text("Track scores and calculate handicaps")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .minimumScaleFactor(0.8)
                            .lineLimit(3)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 12)
                    .padding(.horizontal)
                    
                    // Stats Overview
                    HStack(spacing: adaptiveStatsSpacing) {
                        StatCard(
                            title: "Players",
                            value: "\(playerStore.players.count)",
                            icon: "person.2.fill",
                            color: .blue
                        )
                        
                        StatCard(
                            title: "Total Rounds",
                            value: "\(scoreStore.scores.count)",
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
                    
                    // Navigation Cards
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: adaptiveGridSpacing),
                        GridItem(.flexible(), spacing: adaptiveGridSpacing)
                    ], spacing: adaptiveGridSpacing) {
                        NavigationCard(
                            title: "Players",
                            subtitle: "View profiles & handicaps",
                            icon: "person.circle.fill",
                            color: .blue,
                            destination: PlayerListView(playerStore: playerStore)
                        )
                        
                        Button(action: { showScoreEntry = true }) {
                            VStack(alignment: .leading, spacing: adaptiveCardSpacing) {
                                HStack {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.title2)
                                        .foregroundStyle(.green.gradient)
                                    Spacer()
                                }
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Score Entry")
                                        .font(.headline)
                                        .foregroundStyle(.primary)
                                        .minimumScaleFactor(0.8)
                                        .lineLimit(2)
                                    
                                    Text("Quick round entry")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                        .minimumScaleFactor(0.7)
                                        .lineLimit(3)
                                }
                                
                                Spacer()
                            }
                            .padding(adaptiveCardPadding)
                            .frame(height: adaptiveCardHeight)
                            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(.tertiary, lineWidth: 0.5)
                            )
                            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
                        }
                        .buttonStyle(CardButtonStyle())
                        
                        NavigationCard(
                            title: "Score Records",
                            subtitle: "View, edit & manage all rounds",
                            icon: "doc.text.magnifyingglass",
                            color: .teal,
                            destination: ScoreManagementView(scoreStore: scoreStore, playerStore: playerStore)
                        )
                        
                        NavigationCard(
                            title: "Handicap Report",
                            subtitle: "Official USGA calculations",
                            icon: "chart.bar.fill",
                            color: .orange,
                            destination: HandicapReportView(players: playerStore.players, scores: scoreStore.scores)
                        )
                    }
                    .padding(.horizontal)
                    
                    Spacer(minLength: 20)
                }
            }
            .background(Color(.systemGroupedBackground))
        }
        .preferredColorScheme(themeManager.currentTheme.colorScheme)
        .sheet(isPresented: $showScoreEntry) {
            BatchScoreEntryView(playerStore: playerStore, scoreStore: scoreStore)
        }
        .sheet(isPresented: $showSettings) {
            SettingsView(playerStore: playerStore, scoreStore: scoreStore, themeManager: themeManager)
        }
    }
    
    // MARK: - Adaptive Properties
    private var adaptiveMainSpacing: CGFloat {
        switch dynamicTypeSize {
        case .xSmall, .small, .medium: return 20
        case .large, .xLarge: return 24
        case .xxLarge, .xxxLarge: return 28
        default: return 32 // Accessibility sizes
        }
    }
    
    private var adaptiveStatsSpacing: CGFloat {
        dynamicTypeSize >= .large ? 12 : 16
    }
    
    private var adaptiveGridSpacing: CGFloat {
        dynamicTypeSize >= .large ? 12 : 16
    }
    
    private var adaptiveCardHeight: CGFloat {
        switch dynamicTypeSize {
        case .xSmall, .small, .medium: return 120
        case .large, .xLarge: return 140
        case .xxLarge, .xxxLarge: return 160
        default: return 180 // Accessibility sizes
        }
    }
    
    private var adaptiveCardPadding: CGFloat {
        dynamicTypeSize >= .large ? 20 : 16
    }
    
    private var adaptiveCardSpacing: CGFloat {
        dynamicTypeSize >= .large ? 16 : 12
    }
    
    private var adaptiveHeaderIconSize: CGFloat {
        switch dynamicTypeSize {
        case .xSmall, .small, .medium: return 50
        case .large, .xLarge: return 45
        case .xxLarge, .xxxLarge: return 40
        default: return 35 // Smaller icon for very large text
        }
    }
    
    private var averageScoreText: String {
        guard !scoreStore.scores.isEmpty else { return "0" }
        let avg = Double(scoreStore.scores.map { $0.score }.reduce(0, +)) / Double(scoreStore.scores.count)
        return String(format: "%.1f", avg)
    }
}

// MARK: - Supporting Views

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    @Environment(\.dynamicTypeSize) var dynamicTypeSize
    
    private var adaptiveSpacing: CGFloat {
        dynamicTypeSize >= .large ? 10 : 8
    }
    
    private var adaptivePadding: CGFloat {
        switch dynamicTypeSize {
        case .xSmall, .small, .medium: return 16
        case .large, .xLarge: return 18
        case .xxLarge, .xxxLarge: return 20
        default: return 24
        }
    }
    
    var body: some View {
        VStack(spacing: adaptiveSpacing) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color.gradient)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(.primary)
                .minimumScaleFactor(0.6)
                .lineLimit(2)
                .multilineTextAlignment(.center)
            
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .minimumScaleFactor(0.8)
                .lineLimit(2)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, adaptivePadding)
        .background(
            LinearGradient(
                colors: [color.opacity(0.08), color.opacity(0.03)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 12)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(color.opacity(0.2), lineWidth: 0.5)
        )
        .shadow(color: .black.opacity(0.03), radius: 4, x: 0, y: 2)
    }
}

struct NavigationCard<Destination: View>: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let destination: Destination
    @Environment(\.dynamicTypeSize) var dynamicTypeSize
    
    private var adaptiveCardHeight: CGFloat {
        switch dynamicTypeSize {
        case .xSmall, .small, .medium: return 120
        case .large, .xLarge: return 140
        case .xxLarge, .xxxLarge: return 160
        default: return 180
        }
    }
    
    private var adaptiveCardPadding: CGFloat {
        dynamicTypeSize >= .large ? 20 : 16
    }
    
    private var adaptiveCardSpacing: CGFloat {
        dynamicTypeSize >= .large ? 16 : 12
    }
    
    var body: some View {
        NavigationLink(destination: destination) {
            VStack(alignment: .leading, spacing: adaptiveCardSpacing) {
                HStack {
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundStyle(color.gradient)
                    Spacer()
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .minimumScaleFactor(0.8)
                        .lineLimit(2)
                    
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .minimumScaleFactor(0.7)
                        .lineLimit(3)
                }
                
                Spacer()
            }
            .padding(adaptiveCardPadding)
            .frame(height: adaptiveCardHeight)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(.tertiary, lineWidth: 0.5)
            )
            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(CardButtonStyle())
    }
}

struct CardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .opacity(configuration.isPressed ? 0.8 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}
