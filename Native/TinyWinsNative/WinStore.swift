import Foundation

@MainActor
final class WinStore: ObservableObject {
    @Published private(set) var wins: [Win] = []

    private let storageURL: URL
    private let calendar = Calendar.current

    init() {
        let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
            .appendingPathComponent("TinyWinsNative", isDirectory: true)
        storageURL = folder.appendingPathComponent("wins.json")
        load()
    }

    var recentWins: [Win] {
        wins.sorted { $0.createdAt > $1.createdAt }
    }

    var streak: Int {
        let days = Set(wins.map { calendar.startOfDay(for: $0.date) })
        var count = 0

        while let day = calendar.date(byAdding: .day, value: -count, to: calendar.startOfDay(for: .now)),
              days.contains(day) {
            count += 1
        }

        return count
    }

    var winsThisWeek: Int {
        guard let start = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: .now)) else {
            return 0
        }

        return wins.filter { $0.date >= start }.count
    }

    func add(text: String, category: WinCategory) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        wins.append(Win(text: trimmed, category: category))
        save()
    }

    func clear() {
        wins.removeAll()
        save()
    }

    private func load() {
        do {
            let data = try Data(contentsOf: storageURL)
            wins = try JSONDecoder().decode([Win].self, from: data)
        } catch {
            wins = []
        }
    }

    private func save() {
        do {
            try FileManager.default.createDirectory(at: storageURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            let data = try JSONEncoder().encode(wins)
            try data.write(to: storageURL, options: .atomic)
        } catch {
            assertionFailure("Could not save wins: \(error)")
        }
    }
}
