import SwiftUI
import UniformTypeIdentifiers
import Foundation

struct DataImportView: View {
    @ObservedObject var playerStore: PlayerStore
    @ObservedObject var scoreStore: ScoreStore
    @Environment(\.presentationMode) var presentationMode
    
    @State private var showingPlayerImport = false
    @State private var showingScoreImport = false
    @State private var shareItem: ShareItem?
    
    var body: some View {
        VStack(spacing: 0) {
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
                
                Text("Data Management")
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
            
            // Scrollable content
            ScrollView {
                LazyVStack(spacing: 20) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "arrow.up.arrow.down.circle")
                            .font(.system(size: 50))
                            .foregroundStyle(.blue.gradient)
                        
                        Text("Import & Export")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Manage your club data")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 20)
                    
                    // Export buttons
                    VStack(spacing: 12) {
                        Button(action: exportPlayers) {
                            HStack {
                                Image(systemName: "person.2.fill")
                                    .font(.title2)
                                Text("Export Players")
                                    .font(.headline)
                                Spacer()
                                Text("\(playerStore.players.count)")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 16)
                            .background(.blue.gradient, in: RoundedRectangle(cornerRadius: 12))
                        }
                        .disabled(playerStore.players.isEmpty)
                        
                        Button(action: exportScores) {
                            HStack {
                                Image(systemName: "chart.line.uptrend.xyaxis")
                                    .font(.title2)
                                Text("Export Scores")
                                    .font(.headline)
                                Spacer()
                                Text("\(scoreStore.scores.count)")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 16)
                            .background(.green.gradient, in: RoundedRectangle(cornerRadius: 12))
                        }
                        .disabled(scoreStore.scores.isEmpty)
                    }
                    .padding(.horizontal, 20)
                    
                    // Import cards
                    VStack(spacing: 12) {
                        // Player import
                        Button(action: { showingPlayerImport = true }) {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Image(systemName: "person.2.fill")
                                        .font(.title2)
                                        .foregroundStyle(.blue)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                        .foregroundStyle(.tertiary)
                                }
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Import Players")
                                        .font(.headline)
                                        .foregroundStyle(.primary)
                                    
                                    Text("Add players from CSV file")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                    
                                    Text("Format: Name,Age,Gender,DefaultTee")
                                        .font(.caption)
                                        .fontDesign(.monospaced)
                                        .foregroundStyle(.tertiary)
                                }
                            }
                            .padding(16)
                            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(.quaternary, lineWidth: 0.5)
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        // Score import
                        Button(action: { showingScoreImport = true }) {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Image(systemName: "chart.line.uptrend.xyaxis")
                                        .font(.title2)
                                        .foregroundStyle(.orange)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                        .foregroundStyle(.tertiary)
                                }
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Import Scores")
                                        .font(.headline)
                                        .foregroundStyle(.primary)
                                    
                                    Text("Add scores from CSV file")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                    
                                    Text("Format: PlayerName,Date,Score,TeeColor")
                                        .font(.caption)
                                        .fontDesign(.monospaced)
                                        .foregroundStyle(.tertiary)
                                }
                            }
                            .padding(16)
                            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(.quaternary, lineWidth: 0.5)
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .padding(.horizontal, 20)
                    
                    // Instructions
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Quick Guide")
                            .font(.headline)
                            .foregroundStyle(.primary)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("• Import players first, then scores")
                            Text("• Export to share with others")
                            Text("• Tee colors: Red, Gold, White, Blue")
                        }
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    }
                    .padding(16)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal, 20)
                    
                    // Bottom spacer
                    Spacer()
                        .frame(height: 80)
                }
            }
        }
        .background(Color(.systemGroupedBackground))
        .sheet(isPresented: $showingPlayerImport) {
            PlayerImportView(playerStore: playerStore)
        }
        .sheet(isPresented: $showingScoreImport) {
            ScoreImportView(scoreStore: scoreStore, playerStore: playerStore)
        }
        .sheet(item: $shareItem) { item in
            ShareSheet(activityItems: [item.url])
        }
    }
    
    private func exportPlayers() {
        print("🔹 Export players button tapped")
        guard !playerStore.players.isEmpty else {
            print("❌ No players to export")
            return
        }
        
        let fileName = "PMCC_Players_\(DateFormatter.exportDate.string(from: Date())).csv"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        
        var csv = "Name,Age,Gender,DefaultTee\n"
        for player in playerStore.players.sorted(by: { $0.name < $1.name }) {
            csv += "\(player.name),\(player.age),\(player.gender.displayName),\(player.defaultTeeColor.displayName)\n"
        }
        
        do {
            try csv.write(to: url, atomically: true, encoding: .utf8)
            print("✅ Players CSV created at: \(url)")
            
            shareItem = ShareItem(id: UUID(), url: url, name: "Players")
            print("✅ Set shareItem for players")
        } catch {
            print("❌ Failed to export players: \(error)")
        }
    }
    
    private func exportScores() {
        print("🔹 Export scores button tapped")
        let fileName = "PMCC_Scores_\(DateFormatter.exportDate.string(from: Date())).csv"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        
        var csv = "PlayerName,Date,Score,TeeColor\n"
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        for score in scoreStore.scores.sorted(by: { $0.date < $1.date }) {
            if let player = playerStore.players.first(where: { $0.id == score.playerID }) {
                csv += "\(player.name),\(dateFormatter.string(from: score.date)),\(score.score),\(score.teeColor.displayName)\n"
            }
        }
        
        do {
            try csv.write(to: url, atomically: true, encoding: .utf8)
            print("✅ Scores CSV created at: \(url)")
            
            shareItem = ShareItem(id: UUID(), url: url, name: "Scores")
            print("✅ Set shareItem for scores")
        } catch {
            print("❌ Failed to export scores: \(error)")
        }
    }
}





struct PlayerImportView: View {
    @ObservedObject var playerStore: PlayerStore
    @Environment(\.presentationMode) var presentationMode
    
    @State private var showingFilePicker = false
    @State private var importResults: ImportResults?
    @State private var showingResults = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                VStack(spacing: 8) {
                    Image(systemName: "person.badge.plus")
                        .font(.system(size: 60))
                        .foregroundStyle(.blue.gradient)
                    
                    Text("Import Players")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Select a CSV file with player data")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 40)
                
                // Format example
                VStack(alignment: .leading, spacing: 12) {
                    Text("Required CSV Format:")
                        .font(.headline)
                        .foregroundStyle(.primary)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Name,Age,Gender,DefaultTee")
                            .font(.body)
                            .fontDesign(.monospaced)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(.quaternary, in: RoundedRectangle(cornerRadius: 8))
                        
                        Text("John Smith,45,Male,White\nJane Doe,38,Female,Red")
                            .font(.body)
                            .fontDesign(.monospaced)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(.quaternary, in: RoundedRectangle(cornerRadius: 8))
                    }
                }
                .padding(20)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal)
                
                Button(action: { showingFilePicker = true }) {
                    HStack {
                        Image(systemName: "doc.badge.plus")
                        Text("Select CSV File")
                    }
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(.blue, in: Capsule())
                }
                .padding(.horizontal)
                
                Spacer()
            }
            .navigationTitle("Import Players")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
        .fileImporter(
            isPresented: $showingFilePicker,
            allowedContentTypes: [.commaSeparatedText, .plainText, .text],
            allowsMultipleSelection: false
        ) { result in
            handlePlayerImport(result: result)
        }
        .alert("Import Results", isPresented: $showingResults) {
            Button("OK") {
                if importResults?.success == true {
                    presentationMode.wrappedValue.dismiss()
                }
            }
        } message: {
            if let results = importResults {
                Text(results.message)
            }
        }
    }
    
    private func handlePlayerImport(result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let picked = urls.first else { return }
            do {
                let local = try copyPickedFileToDocuments(picked)       // copy into Documents/Imports
                let text  = try loadTextUTF8(withBOMFix: local)          // read from the local copy
                let results = importPlayers(from: text)
                importResults = results
                showingResults = true
            } catch {
                importResults = ImportResults(success: false, message: "Failed to import: \(error.localizedDescription)")
                showingResults = true
            }
        case .failure(let error):
            importResults = ImportResults(success: false, message: "Failed to select file: \(error.localizedDescription)")
            showingResults = true
        }
    }
    
    private func importPlayers(from csvContent: String) -> ImportResults {
        let lines = csvContent.components(separatedBy: .newlines).filter { !$0.isEmpty }
        guard lines.count > 1 else {
            return ImportResults(success: false, message: "CSV file appears to be empty or invalid")
        }
        
        let header = lines[0]
        let expectedHeader = "Name,Age,Gender,DefaultTee"
        guard header.trimmingCharacters(in: .whitespacesAndNewlines) == expectedHeader else {
            return ImportResults(success: false, message: "Invalid header. Expected: \(expectedHeader)")
        }
        
        var imported = 0
        var skipped = 0
        var errors: [String] = []
        
        for (index, line) in lines.dropFirst().enumerated() {
            let components = line.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            guard components.count == 4 else {
                errors.append("Row \(index + 2): Invalid number of columns")
                continue
            }
            
            let name = components[0]
            guard let age = Int(components[1]) else {
                errors.append("Row \(index + 2): Invalid age '\(components[1])'")
                continue
            }
            
            let genderString = components[2]
            guard let gender = Gender.allCases.first(where: { $0.displayName == genderString }) else {
                errors.append("Row \(index + 2): Invalid gender '\(genderString)'. Use 'Male' or 'Female'")
                continue
            }
            
            let teeString = components[3]
            guard let teeColor = TeeColor.allCases.first(where: { $0.displayName == teeString }) else {
                errors.append("Row \(index + 2): Invalid tee color '\(teeString)'. Use 'Red', 'Gold', 'White', or 'Blue'")
                continue
            }
            
            // Check for duplicates
            if playerStore.players.contains(where: { $0.name.lowercased() == name.lowercased() }) {
                skipped += 1
                continue
            }
            
            let player = Player(name: name, age: age, gender: gender, defaultTeeColor: teeColor)
            playerStore.add(player)
            imported += 1
        }
        
        let message = "Imported \(imported) players" +
                     (skipped > 0 ? ", skipped \(skipped) duplicates" : "") +
                     (errors.isEmpty ? "" : "\n\nErrors:\n" + errors.joined(separator: "\n"))
        
        return ImportResults(success: imported > 0, message: message)
    }
}

struct ScoreImportView: View {
    @ObservedObject var scoreStore: ScoreStore
    @ObservedObject var playerStore: PlayerStore
    @Environment(\.presentationMode) var presentationMode
    
    @State private var showingFilePicker = false
    @State private var importResults: ImportResults?
    @State private var showingResults = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                VStack(spacing: 8) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.system(size: 60))
                        .foregroundStyle(.green.gradient)
                    
                    Text("Import Scores")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Select a CSV file with score data")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 40)
                
                // Format example
                VStack(alignment: .leading, spacing: 12) {
                    Text("Required CSV Format:")
                        .font(.headline)
                        .foregroundStyle(.primary)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("PlayerName,Date,Score,TeeColor")
                            .font(.body)
                            .fontDesign(.monospaced)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(.quaternary, in: RoundedRectangle(cornerRadius: 8))
                        
                        Text("John Smith,2024-01-15,82,White\nJane Doe,2024-01-16,79,Red")
                            .font(.body)
                            .fontDesign(.monospaced)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(.quaternary, in: RoundedRectangle(cornerRadius: 8))
                    }
                }
                .padding(20)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal)
                
                Button(action: { showingFilePicker = true }) {
                    HStack {
                        Image(systemName: "doc.badge.plus")
                        Text("Select CSV File")
                    }
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(.green, in: Capsule())
                }
                .padding(.horizontal)
                
                Spacer()
            }
            .navigationTitle("Import Scores")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
        .fileImporter(
            isPresented: $showingFilePicker,
            allowedContentTypes: [.commaSeparatedText, .plainText, .text],
            allowsMultipleSelection: false
        ) { result in
            handleScoreImport(result: result)
        }
        .alert("Import Results", isPresented: $showingResults) {
            Button("OK") {
                if importResults?.success == true {
                    presentationMode.wrappedValue.dismiss()
                }
            }
        } message: {
            if let results = importResults {
                Text(results.message)
            }
        }
    }
    
    private func handleScoreImport(result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let picked = urls.first else { return }
            do {
                let local = try copyPickedFileToDocuments(picked)
                let text  = try loadTextUTF8(withBOMFix: local)
                let results = importScores(from: text)
                importResults = results
                showingResults = true
            } catch {
                importResults = ImportResults(success: false, message: "Failed to import: \(error.localizedDescription)")
                showingResults = true
            }
        case .failure(let error):
            importResults = ImportResults(success: false, message: "Failed to select file: \(error.localizedDescription)")
            showingResults = true
        }
    }
    
    private func importScores(from csvContent: String) -> ImportResults {
        let lines = csvContent.components(separatedBy: .newlines).filter { !$0.isEmpty }
        guard lines.count > 1 else {
            return ImportResults(success: false, message: "CSV file appears to be empty or invalid")
        }
        
        let header = lines[0]
        let expectedHeader = "PlayerName,Date,Score,TeeColor"
        guard header.trimmingCharacters(in: .whitespacesAndNewlines) == expectedHeader else {
            return ImportResults(success: false, message: "Invalid header. Expected: \(expectedHeader)")
        }
        
        var imported = 0
        var errors: [String] = []
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        print("🔍 Available players: \(playerStore.players.map { $0.name })")
        
        for (index, line) in lines.dropFirst().enumerated() {
            let components = line.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            guard components.count == 4 else {
                errors.append("Row \(index + 2): Invalid number of columns")
                continue
            }
            
            let playerName = components[0]
            print("🔍 Looking for player: '\(playerName)'")
            
            guard let player = playerStore.players.first(where: { $0.name.lowercased() == playerName.lowercased() }) else {
                errors.append("Row \(index + 2): Player '\(playerName)' not found")
                print("❌ Player '\(playerName)' not found in: \(playerStore.players.map { $0.name })")
                continue
            }
            
            print("✅ Found player: '\(player.name)'")
            
            guard let date = dateFormatter.date(from: components[1]) else {
                errors.append("Row \(index + 2): Invalid date '\(components[1])'. Use YYYY-MM-DD format")
                continue
            }
            
            guard let score = Int(components[2]), score > 0, score <= 200 else {
                errors.append("Row \(index + 2): Invalid score '\(components[2])'")
                continue
            }
            
            let teeString = components[3]
            guard let teeColor = TeeColor.allCases.first(where: { $0.displayName == teeString }) else {
                errors.append("Row \(index + 2): Invalid tee color '\(teeString)'. Use 'Red', 'Gold', 'White', or 'Blue'")
                continue
            }
            
            let scoreEntry = ScoreEntry(playerID: player.id, date: date, score: score, teeColor: teeColor)
            scoreStore.add(scoreEntry)
            imported += 1
            print("✅ Imported score for \(player.name): \(score)")
        }
        
        let message = "Imported \(imported) scores" +
                     (errors.isEmpty ? "" : "\n\nErrors:\n" + errors.joined(separator: "\n"))
        
        return ImportResults(success: imported > 0, message: message)
    }
}

struct ShareItem: Identifiable {
    let id: UUID
    let url: URL
    let name: String
}

struct ImportResults {
    let success: Bool
    let message: String
}


// MARK: - File Import Helpers (copy picked file into app sandbox and read)
private func ensureImportsFolder() throws -> URL {
    let docs = try FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
    let imports = docs.appendingPathComponent("Imports", isDirectory: true)
    if !FileManager.default.fileExists(atPath: imports.path) {
        try FileManager.default.createDirectory(at: imports, withIntermediateDirectories: true)
    }
    return imports
}

private func copyPickedFileToDocuments(_ pickedURL: URL) throws -> URL {
    let gotAccess = pickedURL.startAccessingSecurityScopedResource()
    defer { if gotAccess { pickedURL.stopAccessingSecurityScopedResource() } }

    var localURL: URL?
    let coordinator = NSFileCoordinator()

    var coordErr: NSError?
    var closureErr: Error?

    coordinator.coordinate(readingItemAt: pickedURL, options: [], error: &coordErr) { readableURL in
        do {
            let folder = try ensureImportsFolder()
            var dest = folder.appendingPathComponent(readableURL.lastPathComponent)
            if FileManager.default.fileExists(atPath: dest.path) {
                // Avoid overwriting: append timestamp
                let base = dest.deletingPathExtension().lastPathComponent
                let ext = dest.pathExtension
                let stamp = ISO8601DateFormatter().string(from: Date()).replacingOccurrences(of: ":", with: "-")
                dest = folder.appendingPathComponent("\(base)_\(stamp)").appendingPathExtension(ext)
            }
            try FileManager.default.copyItem(at: readableURL, to: dest)
            localURL = dest
        } catch {
            // Capture closure error separately to avoid overlapping access with coordErr/localError
            closureErr = error
        }
    }

    if let e = coordErr { throw e }
    if let e = closureErr { throw e }
    guard let localURL else {
        throw NSError(domain: "Import", code: -1, userInfo: [NSLocalizedDescriptionKey: "Could not copy file into Documents"]) }
    return localURL
}

private func loadTextUTF8(withBOMFix url: URL) throws -> String {
    let data = try Data(contentsOf: url, options: [.mappedIfSafe])
    // Strip UTF-8 BOM if present
    let bom: [UInt8] = [0xEF, 0xBB, 0xBF]
    let cleanData: Data
    if data.count >= 3 && Array(data.prefix(3)) == bom { cleanData = data.dropFirst(3) } else { cleanData = data }
    if let s = String(data: cleanData, encoding: .utf8) { return s }
    if let s = String(data: cleanData, encoding: .utf16LittleEndian) { return s }
    if let s = String(data: cleanData, encoding: .utf16BigEndian) { return s }
    throw NSError(domain: "Import", code: -2, userInfo: [NSLocalizedDescriptionKey: "Unsupported text encoding"]) }


// MARK: - Extensions

extension DateFormatter {
    static let exportDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}
