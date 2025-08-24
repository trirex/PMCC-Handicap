import Foundation

class PlayerStore: ObservableObject {
    @Published var players: [Player] = []

    private let fileURL: URL

    init(filename: String = "players.json") {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        self.fileURL = documents.appendingPathComponent(filename)
        load()
    }

    func load() {
        do {
            let data = try Data(contentsOf: fileURL)
            players = try JSONDecoder().decode([Player].self, from: data)
        } catch {
            players = []
        }
    }

    func save() {
        do {
            let data = try JSONEncoder().encode(players)
            try data.write(to: fileURL)
        } catch {
            print("Error saving players: \(error)")
        }
    }

    func add(_ player: Player) {
        players.append(player)
        save()
    }

    func update(_ player: Player) {
        if let index = players.firstIndex(where: { $0.id == player.id }) {
            players[index] = player
            save()
        }
    }

    func delete(at offsets: IndexSet) {
        players.remove(atOffsets: offsets)
        save()
    }
}
