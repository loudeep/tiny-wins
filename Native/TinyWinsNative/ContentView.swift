import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: WinStore
    @State private var text = ""
    @State private var selectedCategory = WinCategory.health
    @FocusState private var isTextFocused: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    entryForm
                    stats
                    history
                }
                .padding()
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
            }
            .background(Color.tinyBackground)
            .navigationTitle("Tiny Wins")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                if !store.wins.isEmpty {
                    Button("Clear", role: .destructive) {
                        store.clear()
                    }
                }
            }
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 6) {
                Text(Date.now, format: .dateTime.weekday(.wide).month(.abbreviated).day())
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                Text("Tiny Wins")
                    .font(.system(size: 54, weight: .black, design: .rounded))
                    .minimumScaleFactor(0.72)
            }

            Spacer()

            VStack(spacing: 4) {
                Text("\(store.streak)")
                    .font(.system(size: 34, weight: .black, design: .rounded))
                Text("day streak")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.tinyGreen)
            }
            .frame(width: 112, height: 112)
            .background(Color.tinyMint)
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    private var entryForm: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("What is one thing you did today?")
                .font(.headline)

            TextEditor(text: $text)
                .focused($isTextFocused)
                .frame(minHeight: 96)
                .padding(8)
                .background(.background)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.black.opacity(0.12))
                }

            Text("Category")
                .font(.subheadline.weight(.bold))

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 112), spacing: 8)], spacing: 8) {
                ForEach(WinCategory.allCases) { category in
                    Button {
                        selectedCategory = category
                    } label: {
                        Text(category.rawValue)
                            .font(.subheadline.weight(.bold))
                            .frame(maxWidth: .infinity, minHeight: 38)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(selectedCategory == category ? .white : .primary)
                    .background(selectedCategory == category ? Color.tinyGreen : Color.tinyBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay {
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.black.opacity(selectedCategory == category ? 0 : 0.12))
                    }
                }
            }

            Button {
                store.add(text: text, category: selectedCategory)
                text = ""
                selectedCategory = .health
                isTextFocused = true
            } label: {
                Text("Save today's win")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 48)
            }
            .buttonStyle(.borderedProminent)
            .tint(Color.tinyGreen)
            .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding()
        .background(Color.tinySurface)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var stats: some View {
        HStack(spacing: 10) {
            StatTile(value: "\(store.winsThisWeek)", label: "wins this week")
            StatTile(value: "\(store.wins.count)", label: "total wins")
        }
    }

    private var history: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Wins")
                .font(.title3.bold())

            if store.recentWins.isEmpty {
                Text("Your first win will appear here.")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color.tinySurface)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            } else {
                ForEach(store.recentWins.prefix(14)) { win in
                    WinRow(win: win)
                }
            }
        }
    }
}

private struct StatTile: View {
    let value: String
    let label: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(.title.bold())
            Text(label)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.tinySurface.opacity(0.82))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

private struct WinRow: View {
    let win: Win

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(win.date, format: .dateTime.weekday(.abbreviated).month(.abbreviated).day())
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)

                Spacer()

                Text(win.category.rawValue)
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(categoryColor.opacity(0.32))
                    .clipShape(Capsule())
            }

            Text(win.text)
                .font(.body)
        }
        .padding()
        .background(Color.tinySurface)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var categoryColor: Color {
        switch win.category {
        case .health: return .tinyMint
        case .work: return .tinyBlue
        case .learning: return .tinyGold
        case .money: return .tinyMoney
        case .personal: return .tinyRose
        }
    }
}

private extension Color {
    static let tinyBackground = Color(red: 0.96, green: 0.94, blue: 0.89)
    static let tinySurface = Color(red: 1.0, green: 0.98, blue: 0.94)
    static let tinyGreen = Color(red: 0.12, green: 0.44, blue: 0.36)
    static let tinyMint = Color(red: 0.85, green: 0.94, blue: 0.90)
    static let tinyGold = Color(red: 0.95, green: 0.72, blue: 0.29)
    static let tinyRose = Color(red: 0.85, green: 0.42, blue: 0.37)
    static let tinyBlue = Color(red: 0.33, green: 0.47, blue: 0.68)
    static let tinyMoney = Color(red: 0.65, green: 0.80, blue: 0.60)
}
