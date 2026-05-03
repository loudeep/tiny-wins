import Foundation

enum WinCategory: String, CaseIterable, Codable, Identifiable {
    case health = "Health"
    case work = "Work"
    case learning = "Learning"
    case money = "Money"
    case personal = "Personal"

    var id: String { rawValue }
}

struct Win: Identifiable, Codable, Equatable {
    let id: UUID
    var text: String
    var category: WinCategory
    var date: Date
    var createdAt: Date

    init(id: UUID = UUID(), text: String, category: WinCategory, date: Date = .now, createdAt: Date = .now) {
        self.id = id
        self.text = text
        self.category = category
        self.date = Calendar.current.startOfDay(for: date)
        self.createdAt = createdAt
    }
}
