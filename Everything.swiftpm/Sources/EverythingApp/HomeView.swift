import SwiftUI

struct AppEntry: Identifiable {
    enum Category: String, CaseIterable {
        case tools = "Narzędzia"
        case games = "Gry"
    }

    let id: String
    let name: String
    let icon: String
    let color: Color
    let category: Category
    let destination: AnyView
}

struct HomeView: View {
    @State private var query = ""

    private let apps: [AppEntry] = [
        AppEntry(id: "notes", name: "Notatki", icon: "note.text", color: .yellow, category: .tools, destination: AnyView(NotesView())),
        AppEntry(id: "todo", name: "Lista zadań", icon: "checklist", color: .red, category: .tools, destination: AnyView(TodoView())),
        AppEntry(id: "calculator", name: "Kalkulator", icon: "plus.forwardslash.minus", color: .orange, category: .tools, destination: AnyView(CalculatorView())),
        AppEntry(id: "clock", name: "Zegar", icon: "clock.fill", color: .gray, category: .tools, destination: AnyView(ClockView())),
        AppEntry(id: "weather", name: "Pogoda", icon: "cloud.sun.fill", color: .cyan, category: .tools, destination: AnyView(WeatherView())),
        AppEntry(id: "converter", name: "Przelicznik", icon: "ruler", color: .green, category: .tools, destination: AnyView(ConverterView())),
        AppEntry(id: "billsplit", name: "Split rachunku", icon: "receipt.fill", color: .mint, category: .tools, destination: AnyView(BillSplitterView())),
        AppEntry(id: "password", name: "Hasła", icon: "key.fill", color: .indigo, category: .tools, destination: AnyView(PasswordGeneratorView())),
        AppEntry(id: "quotes", name: "Cytaty", icon: "text.quote", color: .brown, category: .tools, destination: AnyView(QuotesView())),
        AppEntry(id: "drawing", name: "Rysowanie", icon: "scribble.variable", color: .purple, category: .tools, destination: AnyView(DrawingView())),
        AppEntry(id: "tictactoe", name: "Kółko i krzyżyk", icon: "gamecontroller.fill", color: .blue, category: .games, destination: AnyView(TicTacToeView())),
        AppEntry(id: "game2048", name: "2048", icon: "square.grid.2x2.fill", color: .orange, category: .games, destination: AnyView(Game2048View())),
        AppEntry(id: "memory", name: "Memory", icon: "brain.head.profile", color: .teal, category: .games, destination: AnyView(MemoryGameView())),
        AppEntry(id: "dice", name: "Kostka", icon: "die.face.5.fill", color: .indigo, category: .games, destination: AnyView(DiceView())),
        AppEntry(id: "coin", name: "Moneta", icon: "dollarsign.circle.fill", color: .yellow, category: .games, destination: AnyView(CoinView()))
    ]

    private var filtered: [AppEntry] {
        query.isEmpty ? apps : apps.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if query.isEmpty {
                        Text("Wszystko w jednej aplikacji — \(apps.count) mini-aplikacji w Twojej kieszeni.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        ForEach(AppEntry.Category.allCases, id: \.self) { category in
                            section(category)
                        }
                    } else {
                        grid(filtered)
                    }

                    Text("Everything v1.0")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                        .frame(maxWidth: .infinity)
                }
                .padding()
            }
            .navigationTitle("Everything")
            .searchable(text: $query, prompt: "Szukaj aplikacji")
        }
    }

    private func section(_ category: AppEntry.Category) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(category.rawValue)
                .font(.title3.bold())
            grid(apps.filter { $0.category == category })
        }
    }

    private func grid(_ entries: [AppEntry]) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 16)], spacing: 20) {
            ForEach(entries) { app in
                NavigationLink(destination: app.destination) {
                    VStack(spacing: 8) {
                        RoundedRectangle(cornerRadius: 14)
                            .fill(app.color.gradient)
                            .frame(width: 60, height: 60)
                            .overlay(
                                Image(systemName: app.icon)
                                    .font(.system(size: 24, weight: .semibold))
                                    .foregroundStyle(.white)
                            )
                            .shadow(color: app.color.opacity(0.35), radius: 6, y: 3)
                        Text(app.name)
                            .font(.caption)
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }
}
