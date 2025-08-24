import Foundation

class ScoreStore: ObservableObject {
    @Published var scores: [ScoreEntry] = []

    private let fileURL: URL

    init(filename: String = "scores.json") {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        self.fileURL = documents.appendingPathComponent(filename)
        load()
    }

    func load() {
        do {
            let data = try Data(contentsOf: fileURL)
            scores = try JSONDecoder().decode([ScoreEntry].self, from: data)
        } catch {
            scores = []
        }
    }

    func save() {
        do {
            let data = try JSONEncoder().encode(scores)
            try data.write(to: fileURL)
        } catch {
            print("Error saving scores: \(error)")
        }
    }

    func add(_ score: ScoreEntry) {
        scores.append(score)
        save()
    }
    
    // Add update method for editing scores
    func update(_ updatedScore: ScoreEntry) {
        if let index = scores.firstIndex(where: { $0.id == updatedScore.id }) {
            scores[index] = updatedScore
            save()
        }
    }
    
    // Add delete method for removing scores
    func delete(_ score: ScoreEntry) {
        scores.removeAll { $0.id == score.id }
        save()
    }
    
    // Add delete by offsets for SwiftUI List
    func delete(at offsets: IndexSet) {
        scores.remove(atOffsets: offsets)
        save()
    }
}
