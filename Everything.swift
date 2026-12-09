// Everything — cała aplikacja w jednym pliku (SwiftUI)
//
// JAK URUCHOMIĆ (Swift Playgrounds na iPadzie lub Xcode):
// 1. Skopiuj CAŁĄ zawartość tego pliku.
// 2. Otwórz plik z napisem @main w projekcie App (np. MyApp.swift) —
//    usuń całą jego treść i wklej ten plik w całości.
// 3. Plik ContentView.swift wyczyść (usuń całą jego treść) — może zostać pusty.
// 4. Uruchom ▶︎. To wszystko.

import SwiftUI
import UIKit

// MARK: - Wejście aplikacji (@main)

@main
struct EverythingApp: App {
    var body: some Scene {
        WindowGroup {
            HomeView()
        }
    }
}

// MARK: - Ekran główny (widok startowy)

// MARK: - Zapis danych i wspólne style

enum Store {
    static func load<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    static func save<T: Encodable>(_ value: T, key: String) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }
}

extension View {
    func cardBackground() -> some View {
        background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))
    }
}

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

struct Note: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String = ""
    var text: String = ""
    var date: Date = Date()
}

struct NotesView: View {
    @State private var notes: [Note] = Store.load([Note].self, key: "everything.notes") ?? []
    @State private var editing: Note?

    var body: some View {
        Group {
            if notes.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "note.text")
                        .font(.system(size: 48))
                        .foregroundStyle(.secondary)
                    Text("Brak notatek")
                        .font(.title3.bold())
                    Text("Dodaj pierwszą notatkę przyciskiem +.")
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(notes) { note in
                        Button {
                            editing = note
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(note.title.isEmpty ? "Bez tytułu" : note.title)
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                                Text(note.text)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(2)
                                Text(note.date, style: .date)
                                    .font(.caption2)
                                    .foregroundStyle(.tertiary)
                            }
                        }
                        .buttonStyle(.plain)
                        .swipeActions {
                            Button(role: .destructive) {
                                notes.removeAll { $0.id == note.id }
                                persist()
                            } label: {
                                Label("Usuń", systemImage: "trash")
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle("Notatki")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            Button {
                editing = Note()
            } label: {
                Image(systemName: "plus")
            }
        }
        .sheet(item: $editing) { note in
            NoteEditor(initial: note) { updated in
                if let index = notes.firstIndex(where: { $0.id == updated.id }) {
                    notes[index] = updated
                } else {
                    notes.insert(updated, at: 0)
                }
                persist()
            }
        }
    }

    private func persist() {
        Store.save(notes, key: "everything.notes")
    }
}

struct NoteEditor: View {
    @Environment(\.dismiss) private var dismiss

    @State private var title: String
    @State private var text: String
    @FocusState private var titleFocused: Bool
    private let initialID: UUID
    private let onSave: (Note) -> Void

    init(initial: Note, onSave: @escaping (Note) -> Void) {
        _title = State(initialValue: initial.title)
        _text = State(initialValue: initial.text)
        initialID = initial.id
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Tytuł", text: $title)
                    .focused($titleFocused)
                Section("Treść") {
                    TextField("Zacznij pisać…", text: $text, axis: .vertical)
                        .lineLimit(6...)
                }
            }
            .navigationTitle("Notatka")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                titleFocused = true
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Anuluj") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Zapisz") {
                        onSave(Note(id: initialID, title: title, text: text, date: Date()))
                        dismiss()
                    }
                }
            }
        }
    }
}

struct TodoItem: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var isDone: Bool = false
}

struct TodoView: View {
    @State private var items: [TodoItem] = Store.load([TodoItem].self, key: "everything.todos") ?? []
    @State private var draft = ""

    private var remaining: Int { items.filter { !$0.isDone }.count }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                TextField("Nowe zadanie…", text: $draft)
                    .onSubmit(add)
                Button {
                    add()
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                }
                .disabled(draft.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding()

            List {
                Section(footer: Text(remaining == 0 ? "Wszystko zrobione! 🎉" : "Zostało \(remaining) zadań")) {
                    ForEach($items) { $item in
                        HStack(spacing: 12) {
                            Button {
                                item.isDone.toggle()
                                persist()
                            } label: {
                                Image(systemName: item.isDone ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(item.isDone ? Color.green : Color.secondary)
                                    .font(.title3)
                            }
                            .buttonStyle(.plain)
                            Text(item.title)
                                .strikethrough(item.isDone)
                                .foregroundStyle(item.isDone ? Color.secondary : Color.primary)
                        }
                    }
                    .onDelete { offsets in
                        items.remove(atOffsets: offsets)
                        persist()
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
        .navigationTitle("Lista zadań")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func persist() {
        Store.save(items, key: "everything.todos")
    }

    private func add() {
        let title = draft.trimmingCharacters(in: .whitespaces)
        guard !title.isEmpty else { return }
        items.insert(TodoItem(title: title), at: 0)
        draft = ""
        persist()
    }
}

struct CalculatorView: View {
    @State private var display = "0"
    @State private var accumulator: Double?
    @State private var pendingOp: String?
    @State private var typing = false

    private let rows: [[String]] = [
        ["AC", "±", "%", "÷"],
        ["7", "8", "9", "×"],
        ["4", "5", "6", "−"],
        ["1", "2", "3", "+"],
        ["0", ".", "="]
    ]

    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            displayRow
            keypad
        }
        .navigationTitle("Kalkulator")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var displayRow: some View {
        HStack {
            Spacer()
            Text(display)
                .font(.system(size: 56, weight: .light).monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(0.4)
                .foregroundStyle(.primary)
        }
        .padding(.horizontal)
    }

    private var keypad: some View {
        Grid(horizontalSpacing: 12, verticalSpacing: 12) {
            ForEach(rows.indices, id: \.self) { row in
                GridRow {
                    ForEach(rows[row], id: \.self) { label in
                        if label == "0" {
                            calcButton(label)
                                .gridCellColumns(2)
                        } else {
                            calcButton(label)
                        }
                    }
                }
            }
        }
        .padding(.horizontal)
        .padding(.bottom, 24)
    }

    private func calcButton(_ label: String) -> some View {
        Button {
            tap(label)
        } label: {
            Text(label)
                .font(.title2.bold())
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 64)
                .background(backgroundFor(label))
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func backgroundFor(_ label: String) -> Color {
        if ["÷", "×", "−", "+", "="].contains(label) { return .orange }
        if ["AC", "±", "%"].contains(label) { return Color.primary.opacity(0.25) }
        return Color.primary.opacity(0.15)
    }

    private func tap(_ label: String) {
        switch label {
        case "AC":
            display = "0"
            accumulator = nil
            pendingOp = nil
            typing = false
        case "±":
            if let value = Double(display) {
                display = format(-value)
            }
        case "%":
            if let value = Double(display) {
                display = format(value / 100)
                typing = false
            }
        case "+", "−", "×", "÷":
            if let acc = accumulator, let op = pendingOp, typing {
                let result = apply(acc, Double(display) ?? 0, op)
                display = format(result)
                accumulator = result.isNaN ? nil : result
            } else {
                accumulator = Double(display)
            }
            pendingOp = label
            typing = false
        case "=":
            if let acc = accumulator, let op = pendingOp {
                let result = apply(acc, Double(display) ?? 0, op)
                display = format(result)
                accumulator = nil
                pendingOp = nil
                typing = false
            }
        case ".":
            if !typing || display == "Błąd" {
                display = "0."
                typing = true
            } else if !display.contains(".") {
                display += "."
            }
        default:
            if !typing || display == "0" || display == "Błąd" {
                display = label
            } else if display.count < 12 {
                display += label
            }
            typing = true
        }
    }

    private func apply(_ a: Double, _ b: Double, _ op: String) -> Double {
        switch op {
        case "+": return a + b
        case "−": return a - b
        case "×": return a * b
        case "÷": return b == 0 ? .nan : a / b
        default: return b
        }
    }

    private func format(_ value: Double) -> String {
        if value.isNaN || value.isInfinite { return "Błąd" }
        if abs(value) >= 1e15 { return String(format: "%.3e", value) }
        if value == value.rounded() && abs(value) < 1e12 { return String(Int64(value)) }
        return String(format: "%g", value)
    }
}

struct ClockView: View {
    private enum Mode: String, CaseIterable {
        case clock = "Zegar"
        case stopwatch = "Stoper"
        case timer = "Minutnik"
    }

    @State private var mode: Mode = .clock

    var body: some View {
        VStack(spacing: 0) {
            Picker("Tryb", selection: $mode) {
                ForEach(Mode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            .padding()

            switch mode {
            case .clock: ClockTab()
            case .stopwatch: StopwatchTab()
            case .timer: TimerTab()
            }
        }
        .navigationTitle("Zegar")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct AnalogClock: View {
    let date: Date

    var body: some View {
        Canvas { context, size in
            drawClock(in: &context, size: size)
        }
        .aspectRatio(1, contentMode: .fit)
    }

    private func drawClock(in context: inout GraphicsContext, size: CGSize) {
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let radius: CGFloat = min(size.width, size.height) / 2 - 6

        context.stroke(
            Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)),
            with: .color(.primary),
            lineWidth: 3
        )

        for i in 0..<60 {
            let angle: Double = Double(i) / 60 * 2 * .pi - .pi / 2
            let isMajor = i % 5 == 0
            var tick = Path()
            tick.move(to: handPoint(center, radius, angle))
            tick.addLine(to: handPoint(center, radius - (isMajor ? 12 : 6), angle))
            context.stroke(tick, with: .color(.primary.opacity(isMajor ? 1 : 0.3)), lineWidth: isMajor ? 3 : 1)
        }

        let components = Calendar.current.dateComponents([.hour, .minute, .second], from: date)
        let second = Double(components.second ?? 0)
        let minute = Double(components.minute ?? 0) + second / 60
        let hour = Double(components.hour ?? 0).truncatingRemainder(dividingBy: 12) + minute / 60

        drawHand(&context, center: center, radius: radius * 0.5, fraction: hour / 12, lineWidth: 6, color: .primary)
        drawHand(&context, center: center, radius: radius * 0.75, fraction: minute / 60, lineWidth: 4, color: .primary)
        drawHand(&context, center: center, radius: radius * 0.85, fraction: second / 60, lineWidth: 2, color: .red)

        context.fill(
            Path(ellipseIn: CGRect(x: center.x - 5, y: center.y - 5, width: 10, height: 10)),
            with: .color(.red)
        )
    }

    private func handPoint(_ center: CGPoint, _ radius: CGFloat, _ angle: Double) -> CGPoint {
        CGPoint(x: center.x + CGFloat(cos(angle)) * radius, y: center.y + CGFloat(sin(angle)) * radius)
    }

    private func drawHand(_ context: inout GraphicsContext, center: CGPoint, radius: CGFloat, fraction: Double, lineWidth: CGFloat, color: Color) {
        let angle = fraction * 2 * .pi - .pi / 2
        var path = Path()
        path.move(to: center)
        path.addLine(to: handPoint(center, radius, angle))
        context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
    }
}

private struct ClockTab: View {
    private let timer = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()
    @State private var now = Date()

    private let zones: [(city: String, id: String)] = [
        ("Warszawa", "Europe/Warsaw"),
        ("Londyn", "Europe/London"),
        ("Nowy Jork", "America/New_York"),
        ("Los Angeles", "America/Los_Angeles"),
        ("Tokio", "Asia/Tokyo")
    ]

    var body: some View {
        VStack(spacing: 16) {
            AnalogClock(date: now)
                .frame(maxWidth: 240)
                .padding(.horizontal)

            Text(now, style: .time)
                .font(.system(size: 44, weight: .thin).monospacedDigit())

            List {
                ForEach(zones, id: \.id) { zone in
                    HStack {
                        Text(zone.city)
                        Spacer()
                        Text(timeString(now, zone: zone.id))
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
        .onReceive(timer) { now = $0 }
    }

    private func timeString(_ date: Date, zone: String) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.timeZone = TimeZone(identifier: zone)
        return formatter.string(from: date)
    }
}

private struct StopwatchTab: View {
    private let timer = Timer.publish(every: 0.05, on: .main, in: .common).autoconnect()

    @State private var now = Date()
    @State private var isRunning = false
    @State private var startedAt: Date?
    @State private var accumulated: TimeInterval = 0
    @State private var laps: [TimeInterval] = []

    private var elapsed: TimeInterval {
        accumulated + (startedAt.map { now.timeIntervalSince($0) } ?? 0)
    }

    var body: some View {
        VStack(spacing: 24) {
            Text(format(elapsed))
                .font(.system(size: 52, weight: .thin).monospacedDigit())
                .padding(.top, 32)

            HStack(spacing: 40) {
                Button {
                    if isRunning {
                        accumulated += startedAt.map { now.timeIntervalSince($0) } ?? 0
                        isRunning = false
                    } else {
                        startedAt = Date()
                        isRunning = true
                    }
                } label: {
                    circleButton(isRunning ? "Stop" : "Start", color: isRunning ? .red : .green)
                }

                Button {
                    if isRunning {
                        let previous = laps.first ?? 0
                        laps.insert(elapsed - previous, at: 0)
                    } else {
                        accumulated = 0
                        startedAt = nil
                        laps = []
                    }
                } label: {
                    circleButton(isRunning ? "Runda" : "Reset", color: .gray)
                }
            }

            if !laps.isEmpty {
                List {
                    ForEach(laps.indices, id: \.self) { index in
                        HStack {
                            Text("Runda \(laps.count - index)")
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text(format(laps[index]))
                                .monospacedDigit()
                        }
                    }
                }
                .listStyle(.plain)
            }
            Spacer()
        }
        .onReceive(timer) { now = $0 }
    }

    private func format(_ time: TimeInterval) -> String {
        String(format: "%02d:%02d.%02d", Int(time) / 60, Int(time) % 60, Int(time * 100) % 100)
    }

    private func circleButton(_ title: String, color: Color) -> some View {
        Text(title)
            .font(.callout.bold())
            .foregroundStyle(.white)
            .frame(width: 92, height: 92)
            .background(Circle().fill(color))
    }
}

private struct TimerTab: View {
    private let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()

    @State private var minutes = 5
    @State private var seconds = 0
    @State private var endDate: Date?
    @State private var pausedRemaining: TimeInterval?
    @State private var finished = false
    @State private var now = Date()

    private var isRunning: Bool { endDate != nil }

    private var remaining: TimeInterval {
        if let end = endDate { return max(0, end.timeIntervalSince(now)) }
        if let paused = pausedRemaining { return paused }
        return TimeInterval(minutes * 60 + seconds)
    }

    var body: some View {
        VStack(spacing: 28) {
            display
            controls
            Spacer()
        }
        .onReceive(timer) { date in
            now = date
            if let end = endDate, end.timeIntervalSince(date) <= 0 {
                endDate = nil
                pausedRemaining = nil
                finished = true
            }
        }
        .alert("Czas minął! ⏰", isPresented: $finished) {
            Button("OK", role: .cancel) {}
        }
    }

    @ViewBuilder
    private var display: some View {
        if isRunning || pausedRemaining != nil {
            Text(format(remaining))
                .font(.system(size: 56, weight: .thin).monospacedDigit())
                .padding(.top, 32)
        } else {
            HStack(spacing: 8) {
                Picker("Minuty", selection: $minutes) {
                    ForEach(0..<60, id: \.self) { Text("\($0) min").tag($0) }
                }
                .pickerStyle(.wheel)
                .frame(maxWidth: .infinity)

                Picker("Sekundy", selection: $seconds) {
                    ForEach(0..<60, id: \.self) { Text("\($0) s").tag($0) }
                }
                .pickerStyle(.wheel)
                .frame(maxWidth: .infinity)
            }
            .frame(maxHeight: 180)
        }
    }

    private var controls: some View {
        HStack(spacing: 32) {
            mainButton
            Button {
                endDate = nil
                pausedRemaining = nil
            } label: {
                circleButton("Reset", color: .gray)
            }
        }
    }

    private var mainButton: some View {
        Button {
            mainAction()
        } label: {
            circleButton(mainTitle, color: mainColor)
        }
    }

    private var mainTitle: String {
        if isRunning { return "Pauza" }
        if pausedRemaining != nil { return "Wznów" }
        return "Start"
    }

    private var mainColor: Color {
        if isRunning { return .orange }
        if pausedRemaining != nil { return .green }
        return .green
    }

    private func mainAction() {
        if isRunning {
            pausedRemaining = remaining
            endDate = nil
        } else if pausedRemaining != nil {
            endDate = now.addingTimeInterval(remaining)
            pausedRemaining = nil
        } else {
            let total = TimeInterval(minutes * 60 + seconds)
            guard total > 0 else { return }
            endDate = now.addingTimeInterval(total)
        }
    }

    private func format(_ time: TimeInterval) -> String {
        String(format: "%02d:%02d", Int(time) / 60, Int(time) % 60)
    }

    private func circleButton(_ title: String, color: Color) -> some View {
        Text(title)
            .font(.callout.bold())
            .foregroundStyle(.white)
            .frame(width: 92, height: 92)
            .background(Circle().fill(color))
    }
}

struct HourEntry: Identifiable {
    let id: Int
    let hour: Int
    let temperature: Double
    let symbol: String
}

struct DayEntry: Identifiable {
    let id: Int
    let name: String
    let min: Double
    let max: Double
    let symbol: String
}

struct MockWeather {
    let city: String
    let temperature: Double
    let feelsLike: Double
    let humidity: Int
    let windSpeed: Double
    let symbol: String
    let description: String
    let hourly: [HourEntry]
    let daily: [DayEntry]

    static let cities = ["Warszawa", "Kraków", "Gdańsk", "Wrocław", "Poznań", "Zakopane", "Sopot"]

    private static let conditions: [(symbol: String, name: String)] = [
        ("sun.max.fill", "Słonecznie"),
        ("cloud.sun.fill", "Częściowe zachmurzenie"),
        ("cloud.fill", "Pochmurno"),
        ("cloud.rain.fill", "Deszczowo"),
        ("cloud.bolt.rain.fill", "Burza"),
        ("snowflake", "Śnieg")
    ]

    static func forCity(_ city: String) -> MockWeather {
        let seed = city.unicodeScalars.reduce(0) { $0 &+ Int($1.value) &* 31 }
        let month = Calendar.current.component(.month, from: Date())
        let base = [-1.0, 0.0, 4.0, 9.0, 14.0, 18.0, 20.0, 19.0, 15.0, 10.0, 5.0, 1.0][month - 1]
        let current = base + (rand(seed, 1) - 0.5) * 6
        let condition = conditions[Int(rand(seed, 2) * Double(conditions.count)) % conditions.count]

        let hourly = (0..<24).map { hour -> HourEntry in
            let dayCurve = sin(Double(hour - 6) / 24 * 2 * .pi)
            let temperature = current + dayCurve * 4 + (rand(seed, 100 + hour) - 0.5) * 1.5
            let symbol = rand(seed, 200 + hour) > 0.75
                ? conditions[Int(rand(seed, 300 + hour) * Double(conditions.count)) % conditions.count].symbol
                : condition.symbol
            return HourEntry(id: hour, hour: hour, temperature: temperature, symbol: symbol)
        }

        let daily = (0..<7).map { day -> DayEntry in
            let date = Calendar.current.date(byAdding: .day, value: day, to: Date()) ?? Date()
            let spread = 2.0 + rand(seed, 400 + day) * 3
            let mid = current + (rand(seed, 500 + day) - 0.5) * 5
            let symbol = conditions[Int(rand(seed, 600 + day) * Double(conditions.count)) % conditions.count].symbol
            return DayEntry(id: day, name: day == 0 ? "Dziś" : dayName(date), min: mid - spread, max: mid + spread, symbol: symbol)
        }

        return MockWeather(
            city: city,
            temperature: current,
            feelsLike: current + (rand(seed, 3) - 0.5) * 2,
            humidity: Int(40 + rand(seed, 4) * 50),
            windSpeed: 2 + rand(seed, 5) * 8,
            symbol: condition.symbol,
            description: condition.name,
            hourly: hourly,
            daily: daily
        )
    }

    private static func rand(_ seed: Int, _ index: Int) -> Double {
        var x = UInt64(truncatingIfNeeded: seed &+ (index &* 0x9E3779B9))
        x ^= x >> 12
        x ^= x << 25
        x ^= x >> 27
        return Double(x % 10000) / 10000.0
    }

    private static func dayName(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        formatter.locale = Locale(identifier: "pl_PL")
        return formatter.string(from: date).capitalized
    }
}

struct WeatherView: View {
    @State private var city = Store.load(String.self, key: "everything.weather.city") ?? "Warszawa"

    private var weather: MockWeather { MockWeather.forCity(city) }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                cityPicker
                currentWeatherCard
                statsCard
                hourlyCard
                dailyCard
            }
            .padding()
        }
        .navigationTitle("Pogoda")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var cityBinding: Binding<String> {
        Binding(
            get: { city },
            set: { newValue in
                city = newValue
                Store.save(newValue, key: "everything.weather.city")
            }
        )
    }

    private var cityPicker: some View {
        Picker("Miasto", selection: cityBinding) {
            ForEach(MockWeather.cities, id: \.self) { Text($0).tag($0) }
        }
        .pickerStyle(.menu)
    }

    private var currentWeatherCard: some View {
        VStack(spacing: 8) {
            Text(weather.city)
                .font(.largeTitle.bold())
            Image(systemName: weather.symbol)
                .font(.system(size: 64))
                .foregroundStyle(.yellow)
            Text("\(Int(weather.temperature.rounded()))°C")
                .font(.system(size: 68, weight: .thin))
            Text(weather.description)
                .font(.title3)
            Text("Odczuwalna: \(Int(weather.feelsLike.rounded()))°C")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .cardBackground()
    }

    private var statsCard: some View {
        HStack(spacing: 16) {
            Label("\(weather.humidity)%", systemImage: "humidity")
                .font(.headline)
            Spacer()
            Label(String(format: "%.1f m/s", weather.windSpeed), systemImage: "wind")
                .font(.headline)
        }
        .padding()
        .cardBackground()
    }

    private var hourlyCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Prognoza godzinowa")
                .font(.headline)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 20) {
                    ForEach(weather.hourly) { hour in
                        HourColumn(hour: hour)
                    }
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardBackground()
    }

    private var dailyCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Prognoza 7-dniowa")
                .font(.headline)
            ForEach(weather.daily) { day in
                DayRow(day: day, daily: weather.daily)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardBackground()
    }
}

private struct HourColumn: View {
    let hour: HourEntry

    var body: some View {
        VStack(spacing: 6) {
            Text(hour.hour == 0 ? "Teraz" : "\(hour.hour):00")
                .font(.caption)
                .foregroundStyle(.secondary)
            Image(systemName: hour.symbol)
                .font(.body)
            Text("\(Int(hour.temperature.rounded()))°")
                .font(.callout.bold())
        }
    }
}

private struct DayRow: View {
    let day: DayEntry
    let daily: [DayEntry]

    private var lowest: Double { daily.map(\.min).min() ?? 0 }
    private var highest: Double { daily.map(\.max).max() ?? 1 }

    var body: some View {
        HStack(spacing: 8) {
            Text(day.name)
                .frame(width: 92, alignment: .leading)
            Image(systemName: day.symbol)
                .frame(width: 30)
            Text("\(Int(day.min.rounded()))°")
                .foregroundStyle(.secondary)
                .frame(width: 38)
            rangeBar
                .frame(height: 6)
            Text("\(Int(day.max.rounded()))°")
                .frame(width: 38, alignment: .trailing)
        }
        .font(.subheadline)
    }

    private var rangeBar: some View {
        GeometryReader { proxy in
            let span = max(highest - lowest, 1)
            let offset = max(0, min(1, (day.min - lowest) / span))
            let width = max(0.1, min(1, (day.max - day.min) / span))
            ZStack(alignment: .leading) {
                Capsule().fill(Color.primary.opacity(0.1))
                Capsule()
                    .fill(LinearGradient(colors: [.cyan, .orange], startPoint: .leading, endPoint: .trailing))
                    .frame(width: proxy.size.width * width)
                    .offset(x: proxy.size.width * offset)
            }
        }
    }
}

struct ConversionCategory: Identifiable {
    let id: String
    let name: String
    let icon: String
    let units: [String]
    let factors: [String: Double]
    let isTemperature: Bool

    init(name: String, icon: String, units: [String], factors: [String: Double], isTemperature: Bool = false) {
        self.id = name
        self.name = name
        self.icon = icon
        self.units = units
        self.factors = factors
        self.isTemperature = isTemperature
    }
}

extension ConversionCategory {
    static let all: [ConversionCategory] = [
        ConversionCategory(
            name: "Długość",
            icon: "ruler",
            units: ["Metr", "Kilometr", "Centymetr", "Milimetr", "Mila", "Stopa", "Cal", "Jard"],
            factors: [
                "Metr": 1,
                "Kilometr": 1000,
                "Centymetr": 0.01,
                "Milimetr": 0.001,
                "Mila": 1609.344,
                "Stopa": 0.3048,
                "Cal": 0.0254,
                "Jard": 0.9144
            ]
        ),
        ConversionCategory(
            name: "Masa",
            icon: "scalemass",
            units: ["Kilogram", "Gram", "Tona", "Funt", "Uncja"],
            factors: [
                "Kilogram": 1,
                "Gram": 0.001,
                "Tona": 1000,
                "Funt": 0.45359237,
                "Uncja": 0.0283495231
            ]
        ),
        ConversionCategory(
            name: "Temperatura",
            icon: "thermometer",
            units: ["Celsjusz", "Fahrenheit", "Kelwin"],
            factors: [:],
            isTemperature: true
        ),
        ConversionCategory(
            name: "Objętość",
            icon: "takeoutbag.and.cup.and.straw",
            units: ["Litr", "Mililitr", "Galon (US)", "Kubek"],
            factors: [
                "Litr": 1,
                "Mililitr": 0.001,
                "Galon (US)": 3.785411784,
                "Kubek": 0.24
            ]
        ),
        ConversionCategory(
            name: "Czas",
            icon: "clock",
            units: ["Sekunda", "Minuta", "Godzina", "Dzień", "Tydzień"],
            factors: [
                "Sekunda": 1,
                "Minuta": 60,
                "Godzina": 3600,
                "Dzień": 86400,
                "Tydzień": 604800
            ]
        ),
        ConversionCategory(
            name: "Prędkość",
            icon: "speedometer",
            units: ["Metry/s", "Kilometry/h", "Mile/h", "Węzły"],
            factors: [
                "Metry/s": 1,
                "Kilometry/h": 0.277777778,
                "Mile/h": 0.44704,
                "Węzły": 0.514444
            ]
        )
    ]
}

private struct ConverterSettings: Codable {
    var categoryIndex = 0
    var fromUnitIndex = 0
    var toUnitIndex = 1
    var input = "1"
}

struct ConverterView: View {
    @State private var settings: ConverterSettings = Store.load(ConverterSettings.self, key: "everything.converter") ?? ConverterSettings()

    private var categoryIndex: Int {
        min(max(0, settings.categoryIndex), ConversionCategory.all.count - 1)
    }
    private var category: ConversionCategory { ConversionCategory.all[categoryIndex] }
    private var fromUnitIndex: Int {
        min(max(0, settings.fromUnitIndex), category.units.count - 1)
    }
    private var toUnitIndex: Int {
        min(max(0, settings.toUnitIndex), category.units.count - 1)
    }
    private var value: Double { Double(settings.input.replacingOccurrences(of: ",", with: ".")) ?? 0 }

    private var result: Double {
        let from = category.units[fromUnitIndex]
        let to = category.units[toUnitIndex]
        if category.isTemperature {
            return Self.convertTemperature(value, from: from, to: to)
        }
        let fromFactor = category.factors[from] ?? 1
        let toFactor = category.factors[to] ?? 1
        return value * fromFactor / toFactor
    }

    var body: some View {
        VStack(spacing: 20) {
            Picker("Kategoria", selection: categoryBinding) {
                ForEach(ConversionCategory.all.indices, id: \.self) { index in
                    Label(ConversionCategory.all[index].name, systemImage: ConversionCategory.all[index].icon)
                        .tag(index)
                }
            }
            .pickerStyle(.menu)

            VStack(spacing: 16) {
                HStack {
                    TextField("Wartość", text: inputBinding)
                        .keyboardType(.decimalPad)
                        .font(.title2.bold())
                    Picker("Z", selection: fromBinding) {
                        ForEach(category.units.indices, id: \.self) { Text(category.units[$0]).tag($0) }
                    }
                    .pickerStyle(.menu)
                }

                Stepper("Wartość: \(format(value))", onIncrement: {
                    settings.input = format(value + 1)
                    persist()
                }, onDecrement: {
                    settings.input = format(value - 1)
                    persist()
                })

                Image(systemName: "arrow.up.arrow.down")
                    .foregroundStyle(.secondary)

                HStack {
                    Text(format(result))
                        .font(.title2.bold().monospacedDigit())
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                    Spacer()
                    Picker("Na", selection: toBinding) {
                        ForEach(category.units.indices, id: \.self) { Text(category.units[$0]).tag($0) }
                    }
                    .pickerStyle(.menu)
                }
            }
            .padding()
            .cardBackground()
            .padding(.horizontal)

            Text("\(settings.input) \(category.units[fromUnitIndex]) = \(format(result)) \(category.units[toUnitIndex])")
                .font(.footnote)
                .foregroundStyle(.secondary)

            Spacer()
        }
        .padding(.top)
        .navigationTitle("Przelicznik")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var categoryBinding: Binding<Int> {
        Binding(
            get: { categoryIndex },
            set: { newValue in
                settings.categoryIndex = newValue
                settings.fromUnitIndex = 0
                settings.toUnitIndex = min(1, ConversionCategory.all[newValue].units.count - 1)
                persist()
            }
        )
    }

    private var fromBinding: Binding<Int> {
        Binding(
            get: { fromUnitIndex },
            set: { settings.fromUnitIndex = $0; persist() }
        )
    }

    private var toBinding: Binding<Int> {
        Binding(
            get: { toUnitIndex },
            set: { settings.toUnitIndex = $0; persist() }
        )
    }

    private var inputBinding: Binding<String> {
        Binding(
            get: { settings.input },
            set: { settings.input = $0; persist() }
        )
    }

    private func persist() {
        Store.save(settings, key: "everything.converter")
    }

    private static func convertTemperature(_ value: Double, from: String, to: String) -> Double {
        let celsius: Double
        switch from {
        case "Fahrenheit": celsius = (value - 32) / 1.8
        case "Kelwin": celsius = value - 273.15
        default: celsius = value
        }
        switch to {
        case "Fahrenheit": return celsius * 1.8 + 32
        case "Kelwin": return celsius + 273.15
        default: return celsius
        }
    }

    private func format(_ value: Double) -> String {
        guard value.isFinite else { return "—" }
        return String(format: "%g", (value * 100000).rounded() / 100000)
    }
}

private struct BillSettings: Codable {
    var amountText = "100"
    var people = 2
    var tipPercent = 10.0
}

struct BillSplitterView: View {
    @State private var settings: BillSettings = Store.load(BillSettings.self, key: "everything.bill") ?? BillSettings()

    private var amount: Double { Double(settings.amountText.replacingOccurrences(of: ",", with: ".")) ?? 0 }
    private var tip: Double { amount * settings.tipPercent / 100 }
    private var total: Double { amount + tip }
    private var perPerson: Double { total / Double(max(settings.people, 1)) }
    private var peopleWord: String {
        settings.people == 1 ? "osoba" : settings.people < 5 ? "osoby" : "osób"
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                card {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Kwota rachunku")
                            .font(.headline)
                        TextField("0", text: amountBinding)
                            .keyboardType(.decimalPad)
                            .font(.system(size: 40, weight: .bold))
                        Stepper("Kwota: \(format(amount)) zł", onIncrement: {
                            settings.amountText = format(amount + 10)
                            persist()
                        }, onDecrement: {
                            settings.amountText = format(max(0, amount - 10))
                            persist()
                        })
                    }
                }

                card {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Napiwek: \(Int(settings.tipPercent))%")
                            .font(.headline)
                        Slider(value: tipBinding, in: 0...30, step: 1)
                        Text("\(format(tip)) zł")
                            .foregroundStyle(.secondary)
                    }
                }

                card {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Liczba osób")
                            .font(.headline)
                        Stepper("\(settings.people) \(peopleWord)", value: peopleBinding, in: 1...30)
                    }
                }

                card {
                    VStack(spacing: 10) {
                        row("Razem z napiwkiem", "\(format(total)) zł")
                        Divider()
                        row("Na osobę", "\(format(perPerson)) zł")
                            .font(.title3.bold())
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Split rachunku")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var amountBinding: Binding<String> {
        Binding(get: { settings.amountText }, set: { settings.amountText = $0; persist() })
    }

    private var tipBinding: Binding<Double> {
        Binding(get: { settings.tipPercent }, set: { settings.tipPercent = $0; persist() })
    }

    private var peopleBinding: Binding<Int> {
        Binding(get: { settings.people }, set: { settings.people = $0; persist() })
    }

    private func persist() {
        Store.save(settings, key: "everything.bill")
    }

    private func card<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardBackground()
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .monospacedDigit()
        }
    }

    private func format(_ value: Double) -> String {
        String(format: "%.2f", value)
    }
}

struct PasswordGeneratorView: View {
    @State private var length = 16.0
    @State private var useUppercase = true
    @State private var useDigits = true
    @State private var useSymbols = true
    @State private var password = ""

    var body: some View {
        VStack(spacing: 20) {
            Text(password.isEmpty ? "—" : password)
                .font(.system(.title3, design: .monospaced).bold())
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .minimumScaleFactor(0.6)
                .padding()
                .frame(maxWidth: .infinity, minHeight: 110)
                .cardBackground()

            Button {
                UIPasteboard.general.string = password
            } label: {
                Label("Kopiuj", systemImage: "doc.on.doc")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .disabled(password.isEmpty)

            VStack(alignment: .leading, spacing: 16) {
                Text("Długość: \(Int(length))")
                Slider(value: $length, in: 8...40, step: 1)
                Toggle("Wielkie litery (A-Z)", isOn: $useUppercase)
                Toggle("Cyfry (0-9)", isOn: $useDigits)
                Toggle("Znaki specjalne (!@#)", isOn: $useSymbols)
            }
            .padding()
            .cardBackground()

            Button {
                generate()
            } label: {
                Label("Generuj", systemImage: "arrow.clockwise")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.purple)

            Spacer()
        }
        .padding()
        .navigationTitle("Generator haseł")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: generate)
    }

    private func generate() {
        var charset = "abcdefghijklmnopqrstuvwxyz"
        if useUppercase { charset += "ABCDEFGHIJKLMNOPQRSTUVWXYZ" }
        if useDigits { charset += "0123456789" }
        if useSymbols { charset += "!@#$%^&*-_=+?" }
        let chars = Array(charset)
        password = String((0..<Int(length)).map { _ in chars.randomElement()! })
    }
}

struct Quote: Identifiable {
    let id = UUID()
    let text: String
    let author: String
}

struct QuotesView: View {
    private static let quotes: [Quote] = [
        Quote(text: "Życie jest tym, co nam się przydarza, kiedy busy inne plany.", author: "John Lennon"),
        Quote(text: "Jedyną drogą do wielkiej pracy jest kochać to, co robisz.", author: "Steve Jobs"),
        Quote(text: "Nie czekaj. Nigdy nie będzie właściwego momentu.", author: "Napoleon Hill"),
        Quote(text: "Prostota jest najwyższą formą wyrafinowania.", author: "Leonardo da Vinci"),
        Quote(text: "Nie chodzi o to, ile masz, ale ile dajesz.", author: "Aristoteles"),
        Quote(text: "Kto nie ryzykuje, ten nie pije szampana.", author: "Przysłowie polskie"),
        Quote(text: "Bez entuzjazmu nigdy nie dokonało się nic wielkiego.", author: "Ralph Waldo Emerson"),
        Quote(text: "Wyobraźnia jest ważniejsza niż wiedza.", author: "Albert Einstein"),
        Quote(text: "Podróż tysiąca mil zaczyna się od jednego kroku.", author: "Lao-tsy"),
        Quote(text: "Powodzenie to suma małych wysiłków powtarzanych co dzień.", author: "Robert Collier"),
        Quote(text: "Nie licz dni — spraw, aby dni się liczyły.", author: "Mohammed Ali"),
        Quote(text: "Jedyną osobą, którą musisz przewyższać, jesteś ty sam z wczoraj.", author: "Anonim")
    ]

    @State private var index = Store.load(Int.self, key: "everything.quotes.index") ?? 0

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            VStack(spacing: 16) {
                Image(systemName: "text.quote")
                    .font(.title)
                    .foregroundStyle(.secondary)
                Text(QuotesView.quotes[index].text)
                    .font(.title3)
                    .italic()
                    .multilineTextAlignment(.center)
                Text("— \(QuotesView.quotes[index].author)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(28)
            .frame(maxWidth: .infinity)
            .background(Color.brown.opacity(0.12), in: RoundedRectangle(cornerRadius: 20))
            .padding(.horizontal)

            Button {
                var next = index
                if QuotesView.quotes.count > 1 {
                    while next == index {
                        next = Int.random(in: 0..<QuotesView.quotes.count)
                    }
                }
                withAnimation(.spring()) {
                    index = next
                }
                Store.save(next, key: "everything.quotes.index")
            } label: {
                Label("Nowy cytat", systemImage: "shuffle")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.brown)
            .padding(.horizontal)

            Spacer()
        }
        .navigationTitle("Cytaty")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if index >= QuotesView.quotes.count {
                index = 0
            }
        }
    }
}

struct DrawingStroke: Codable {
    var points: [CGPoint] = []
    var paletteIndex: Int = 0
    var width: CGFloat = 4
}

struct DrawingView: View {
    @State private var strokes: [DrawingStroke] = Store.load([DrawingStroke].self, key: "everything.drawing") ?? []
    @State private var currentStroke: DrawingStroke?
    @State private var paletteIndex = 0
    @State private var width: CGFloat = 4

    private let palette: [Color] = [.blue, .red, .green, .orange, .purple, .pink, .brown, .black]

    private var color: Color { palette[paletteIndex] }

    var body: some View {
        VStack(spacing: 12) {
            Canvas { context, size in
                for stroke in strokes + (currentStroke.map { [$0] } ?? []) {
                    guard let first = stroke.points.first else { continue }
                    var path = Path()
                    path.move(to: first)
                    for point in stroke.points.dropFirst() {
                        path.addLine(to: point)
                    }
                    let index = max(0, min(stroke.paletteIndex, palette.count - 1))
                    context.stroke(
                        path,
                        with: .color(palette[index]),
                        style: StrokeStyle(lineWidth: stroke.width, lineCap: .round, lineJoin: .round)
                    )
                }
            }
            .background(Color.primary.opacity(0.04))
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        if currentStroke == nil {
                            currentStroke = DrawingStroke(points: [], paletteIndex: paletteIndex, width: width)
                        }
                        currentStroke?.points.append(value.location)
                    }
                    .onEnded { _ in
                        if let stroke = currentStroke, !stroke.points.isEmpty {
                            strokes.append(stroke)
                            persist()
                        }
                        currentStroke = nil
                    }
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .frame(maxHeight: .infinity)

            HStack(spacing: 10) {
                ForEach(palette.indices, id: \.self) { index in
                    Circle()
                        .fill(palette[index])
                        .frame(width: paletteIndex == index ? 30 : 24, height: paletteIndex == index ? 30 : 24)
                        .overlay(
                            Circle()
                                .strokeBorder(Color.primary.opacity(0.2), lineWidth: 1)
                        )
                        .onTapGesture { paletteIndex = index }
                }
                Spacer()
                Button {
                    strokes.removeLast()
                    persist()
                } label: {
                    Image(systemName: "arrow.uturn.backward")
                }
                .disabled(strokes.isEmpty)

                Button(role: .destructive) {
                    strokes.removeAll()
                    persist()
                } label: {
                    Image(systemName: "trash")
                }
                .disabled(strokes.isEmpty)
            }
            .padding(.horizontal)

            HStack {
                Image(systemName: "pencil.tip")
                Slider(value: $width, in: 1...20)
                Text("\(Int(width)) px")
                    .monospacedDigit()
                    .font(.caption)
                    .frame(width: 44)
            }
            .padding(.horizontal)
        }
        .padding(.vertical)
        .navigationTitle("Rysowanie")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func persist() {
        Store.save(strokes, key: "everything.drawing")
    }
}

struct TicTacToeView: View {
    private static let winLines = [
        [0, 1, 2], [3, 4, 5], [6, 7, 8],
        [0, 3, 6], [1, 4, 7], [2, 5, 8],
        [0, 4, 8], [2, 4, 6]
    ]

    @State private var board: [String?] = Array(repeating: nil, count: 9)
    @State private var playerTurn = true
    @State private var xScore = Store.load(Int.self, key: "everything.ttt.x") ?? 0
    @State private var oScore = Store.load(Int.self, key: "everything.ttt.o") ?? 0
    @State private var draws = Store.load(Int.self, key: "everything.ttt.d") ?? 0
    @State private var message = "Twój ruch (X)"

    private var gameOver: Bool {
        Self.winner(of: board) != nil || !board.contains(nil)
    }

    var body: some View {
        VStack(spacing: 24) {
            Text(message)
                .font(.headline)
            boardGrid
            scoreRow
            resetButton
        }
        .padding()
        .navigationTitle("Kółko i krzyżyk")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var boardGrid: some View {
        Grid(horizontalSpacing: 8, verticalSpacing: 8) {
            ForEach(0..<3, id: \.self) { row in
                GridRow {
                    ForEach(0..<3, id: \.self) { col in
                        cell(row: row, col: col)
                    }
                }
            }
        }
        .padding(.horizontal)
    }

    private func cell(row: Int, col: Int) -> some View {
        let index = row * 3 + col
        return Button {
            play(index)
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.primary.opacity(0.06))
                Text(board[index] ?? "")
                    .font(.system(size: 44, weight: .bold))
                    .foregroundStyle(board[index] == "X" ? Color.blue : Color.red)
            }
        }
        .buttonStyle(.plain)
        .frame(height: 90)
        .disabled(board[index] != nil || !playerTurn || gameOver)
    }

    private var scoreRow: some View {
        HStack(spacing: 24) {
            scoreLabel("Ty (X)", xScore, color: .blue)
            scoreLabel("Remisy", draws, color: .secondary)
            scoreLabel("AI (O)", oScore, color: .red)
        }
    }

    private var resetButton: some View {
        Button("Nowa runda") {
            resetBoard()
        }
        .buttonStyle(.bordered)
    }

    private static func winner(of board: [String?]) -> String? {
        for line in winLines {
            let values = line.map { board[$0] }
            if let first = values.first, first != nil, values.allSatisfy({ $0 == first }) {
                return first
            }
        }
        return nil
    }

    private func play(_ index: Int) {
        guard playerTurn, board[index] == nil, !gameOver else { return }
        board[index] = "X"
        if finishTurn() { return }
        playerTurn = false
        message = "Ruch AI…"
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            aiMove()
        }
    }

    private func aiMove() {
        let empty = board.indices.filter { board[$0] == nil }
        guard !empty.isEmpty, !gameOver else { return }

        var choice = empty.randomElement()!
        var moved = false

        for index in empty {
            board[index] = "O"
            if Self.winner(of: board) == "O" {
                board[index] = nil
                choice = index
                moved = true
                break
            }
            board[index] = nil
        }

        if !moved {
            for index in empty {
                board[index] = "X"
                if Self.winner(of: board) == "X" {
                    board[index] = nil
                    choice = index
                    moved = true
                    break
                }
                board[index] = nil
            }
        }

        if !moved, board[4] == nil {
            choice = 4
        }

        board[choice] = "O"
        if !finishTurn() {
            playerTurn = true
            message = "Twój ruch (X)"
        }
    }

    @discardableResult
    private func finishTurn() -> Bool {
        if let winner = Self.winner(of: board) {
            if winner == "X" {
                xScore += 1
                message = "Wygrałeś! 🎉"
            } else {
                oScore += 1
                message = "Wygrało AI 🤖"
            }
            playerTurn = false
            persistScores()
            return true
        }
        if !board.contains(nil) {
            draws += 1
            message = "Remis 🤝"
            persistScores()
            return true
        }
        return false
    }

    private func resetBoard() {
        board = Array(repeating: nil, count: 9)
        playerTurn = true
        message = "Twój ruch (X)"
    }

    private func persistScores() {
        Store.save(xScore, key: "everything.ttt.x")
        Store.save(oScore, key: "everything.ttt.o")
        Store.save(draws, key: "everything.ttt.d")
    }

    private func scoreLabel(_ title: String, _ value: Int, color: Color) -> some View {
        VStack(spacing: 2) {
            Text("\(value)")
                .font(.title2.bold())
                .foregroundStyle(color)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

private struct SavedGame2048: Codable {
    var board: [[Int]]
    var score: Int
    var reached: Bool
}

struct Game2048View: View {
    private enum Direction {
        case left, right, up, down
    }

    @State private var board: [[Int]] = Array(repeating: Array(repeating: 0, count: 4), count: 4)
    @State private var score = 0
    @State private var best = Store.load(Int.self, key: "everything.2048.best") ?? 0
    @State private var showWin = false
    @State private var gameOver = false
    @State private var reached2048 = false

    var body: some View {
        VStack(spacing: 16) {
            scoreHeader
            gameBoard
            Text("Przesuń palcem, aby łączyć kafelki. Osiągnij 2048!")
                .font(.footnote)
                .foregroundStyle(.secondary)
            newGameButton
        }
        .padding(.top)
        .navigationTitle("2048")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if let saved = Store.load(SavedGame2048.self, key: "everything.2048.game") {
                board = saved.board
                score = saved.score
                reached2048 = saved.reached
            } else {
                newGame()
            }
        }
        .alert("Gratulacje! Osiągnąłeś 2048! 🎉", isPresented: $showWin) {
            Button("Gram dalej", role: .cancel) {}
        }
        .alert("Koniec gry! Wynik: \(score)", isPresented: $gameOver) {
            Button("Nowa gra") {
                newGame()
            }
        }
    }

    private var scoreHeader: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("WYNIK")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("\(score)")
                    .font(.title2.bold())
            }
            Spacer()
            VStack(alignment: .trailing) {
                Text("REKORD")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("\(best)")
                    .font(.title2.bold())
            }
        }
        .padding(.horizontal)
    }

    private var gameBoard: some View {
        Grid(horizontalSpacing: 10, verticalSpacing: 10) {
            ForEach(board.indices, id: \.self) { row in
                GridRow {
                    ForEach(board[row].indices, id: \.self) { col in
                        tile(board[row][col])
                    }
                }
            }
        }
        .padding(10)
        .background(Color.orange.opacity(0.15), in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal)
        .animation(.easeInOut(duration: 0.15), value: board)
        .gesture(swipeGesture)
    }

    private var newGameButton: some View {
        Button("Nowa gra") {
            newGame()
        }
        .buttonStyle(.borderedProminent)
        .tint(.orange)
    }

    private func tile(_ value: Int) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(color(for: value))
            if value != 0 {
                Text("\(value)")
                    .font(.system(size: value < 100 ? 28 : value < 1000 ? 24 : 20, weight: .bold))
                    .foregroundStyle(value <= 4 ? Color.primary : Color.white)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
            }
        }
        .frame(height: 68)
    }

    private var swipeGesture: some Gesture {
        DragGesture(minimumDistance: 20)
            .onEnded { value in
                let horizontal = value.translation.width
                let vertical = value.translation.height
                if abs(horizontal) > abs(vertical) {
                    if horizontal > 0 {
                        move(.right)
                    } else {
                        move(.left)
                    }
                } else {
                    if vertical > 0 {
                        move(.down)
                    } else {
                        move(.up)
                    }
                }
            }
    }

    private func move(_ direction: Direction) {
        guard !gameOver else { return }
        var working = board
        var gained = 0

        switch direction {
        case .left:
            let results = working.map { slide(Array($0)) }
            working = results.map(\.line)
            gained = results.reduce(0) { $0 + $1.gained }
        case .right:
            let results = working.map { slide(Array($0.reversed())) }
            working = results.map { Array($0.line.reversed()) }
            gained = results.reduce(0) { $0 + $1.gained }
        case .up:
            let transposed = transpose(working)
            let results = transposed.map { slide(Array($0)) }
            working = transpose(results.map(\.line))
            gained = results.reduce(0) { $0 + $1.gained }
        case .down:
            let transposed = transpose(working)
            let results = transposed.map { slide(Array($0.reversed())) }
            working = transpose(results.map { Array($0.line.reversed()) })
            gained = results.reduce(0) { $0 + $1.gained }
        }

        guard working != board else { return }
        board = working
        score += gained
        updateBest()
        spawnTile()
        checkEnd()
        persistGame()
    }

    private func persistGame() {
        Store.save(SavedGame2048(board: board, score: score, reached: reached2048), key: "everything.2048.game")
    }

    private func updateBest() {
        if score > best {
            best = score
            Store.save(best, key: "everything.2048.best")
        }
    }

    private func slide(_ row: [Int]) -> (line: [Int], gained: Int) {
        let tiles = row.filter { $0 != 0 }
        var result: [Int] = []
        var gained = 0
        var i = 0
        while i < tiles.count {
            if i + 1 < tiles.count, tiles[i] == tiles[i + 1] {
                let merged = tiles[i] * 2
                result.append(merged)
                gained += merged
                i += 2
            } else {
                result.append(tiles[i])
                i += 1
            }
        }
        while result.count < 4 {
            result.append(0)
        }
        return (result, gained)
    }

    private func transpose(_ matrix: [[Int]]) -> [[Int]] {
        (0..<4).map { col in (0..<4).map { row in matrix[row][col] } }
    }

    private func spawnTile() {
        var empty: [(Int, Int)] = []
        for row in 0..<4 {
            for col in 0..<4 where board[row][col] == 0 {
                empty.append((row, col))
            }
        }
        guard let cell = empty.randomElement() else { return }
        board[cell.0][cell.1] = Int.random(in: 0..<10) < 9 ? 2 : 4
    }

    private func checkEnd() {
        if !reached2048, board.contains(where: { $0.contains(2048) }) {
            reached2048 = true
            showWin = true
        }
        var canMove = false
        for row in 0..<4 {
            for col in 0..<4 {
                if board[row][col] == 0 { canMove = true }
                if row < 3, board[row][col] == board[row + 1][col] { canMove = true }
                if col < 3, board[row][col] == board[row][col + 1] { canMove = true }
            }
        }
        if !canMove {
            gameOver = true
        }
    }

    private func newGame() {
        board = Array(repeating: Array(repeating: 0, count: 4), count: 4)
        score = 0
        gameOver = false
        reached2048 = false
        spawnTile()
        spawnTile()
        persistGame()
    }

    private func color(for value: Int) -> Color {
        switch value {
        case 0: return Color.primary.opacity(0.07)
        case 2: return Color(red: 0.94, green: 0.90, blue: 0.85)
        case 4: return Color(red: 0.93, green: 0.85, blue: 0.72)
        case 8: return Color.orange.opacity(0.8)
        case 16: return Color.orange
        case 32: return Color(red: 0.95, green: 0.5, blue: 0.4)
        case 64: return Color.red
        case 128, 256: return Color.yellow.opacity(0.9)
        case 512, 1024: return Color.green.opacity(0.8)
        default: return Color.purple
        }
    }
}

struct MemoryCard: Identifiable {
    let id = UUID()
    let emoji: String
    var isFaceUp = false
    var isMatched = false
}

struct MemoryGameView: View {
    private static let emojis = ["🐶", "🐱", "🐼", "🦊", "🐸", "🐵", "🦁", "🐷"]

    @State private var cards: [MemoryCard] = []
    @State private var flipped: [Int] = []
    @State private var moves = 0
    @State private var locked = false

    private var isWon: Bool {
        !cards.isEmpty && cards.allSatisfy(\.isMatched)
    }

    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Text("Ruchy: \(moves)")
                    .font(.headline)
                Spacer()
                Button {
                    newGame()
                } label: {
                    Label("Od nowa", systemImage: "arrow.counterclockwise")
                }
            }
            .padding(.horizontal)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 4), spacing: 12) {
                ForEach(cards.indices, id: \.self) { index in
                    Button {
                        tap(index)
                    } label: {
                        cardFace(cards[index])
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)

            if isWon {
                Text("Brawo! Ukończyłeś w \(moves) ruchach! 🎉")
                    .font(.title3.bold())
            }
            Spacer()
        }
        .padding(.top)
        .navigationTitle("Memory")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: newGame)
    }

    @ViewBuilder
    private func cardFace(_ card: MemoryCard) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(card.isMatched ? Color.green.opacity(0.25) : Color.blue.opacity(0.8))
            if card.isFaceUp || card.isMatched {
                Text(card.emoji)
                    .font(.system(size: 40))
            } else {
                Image(systemName: "questionmark")
                    .font(.title)
                    .foregroundStyle(.white)
            }
        }
        .frame(height: 72)
    }

    private func tap(_ index: Int) {
        guard !locked, !cards[index].isFaceUp, !cards[index].isMatched, flipped.count < 2 else { return }
        cards[index].isFaceUp = true
        flipped.append(index)
        guard flipped.count == 2 else { return }

        moves += 1
        let first = flipped[0]
        let second = flipped[1]

        if cards[first].emoji == cards[second].emoji {
            cards[first].isMatched = true
            cards[second].isMatched = true
            flipped = []
        } else {
            locked = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                cards[first].isFaceUp = false
                cards[second].isFaceUp = false
                flipped = []
                locked = false
            }
        }
    }

    private func newGame() {
        cards = Self.emojis.map { MemoryCard(emoji: $0) } + Self.emojis.map { MemoryCard(emoji: $0) }
        cards.shuffle()
        flipped = []
        moves = 0
        locked = false
    }
}

struct DiceView: View {
    @State private var values: [Int] = [3, 5]
    @State private var diceCount = 2
    @State private var rolls = Store.load(Int.self, key: "everything.dice.rolls") ?? 0
    @State private var rotation = 0.0

    var body: some View {
        VStack(spacing: 32) {
            Picker("Liczba kostek", selection: diceCountBinding) {
                ForEach(1...5, id: \.self) { Text("\($0)").tag($0) }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            HStack(spacing: 16) {
                ForEach(values.indices, id: \.self) { index in
                    Text(dieSymbol(values[index]))
                        .font(.system(size: 64))
                        .rotation3DEffect(.degrees(rotation), axis: (x: 1, y: 1, z: 0))
                }
            }
            .animation(.easeInOut(duration: 0.6), value: rotation)

            Text("Suma: \(values.reduce(0, +))")
                .font(.title3.bold())
            Text("Rzutów: \(rolls)")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Button {
                roll()
            } label: {
                Label("Rzuć", systemImage: "dice")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.indigo)
            .padding(.horizontal)

            Spacer()
        }
        .padding(.top)
        .navigationTitle("Kostka")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var diceCountBinding: Binding<Int> {
        Binding(
            get: { diceCount },
            set: { newValue in
                diceCount = newValue
                values = (0..<newValue).map { _ in Int.random(in: 1...6) }
            }
        )
    }

    private func roll() {
        rotation += 720
        values = (0..<diceCount).map { _ in Int.random(in: 1...6) }
        rolls += 1
        Store.save(rolls, key: "everything.dice.rolls")
    }

    private func dieSymbol(_ value: Int) -> String {
        if let scalar = Unicode.Scalar(UInt32(0x2680 + value - 1)) {
            return String(Character(scalar))
        }
        return "🎲"
    }
}

private struct CoinStats: Codable {
    var heads = 0
    var tails = 0
}

struct CoinView: View {
    @State private var result: String?
    @State private var stats = Store.load(CoinStats.self, key: "everything.coin") ?? CoinStats()
    @State private var rotation = 0.0

    var body: some View {
        VStack(spacing: 32) {
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [.yellow, .orange], startPoint: .top, endPoint: .bottom))
                    .frame(width: 160, height: 160)
                    .shadow(radius: 8)
                Text(coinLabel)
                    .font(.system(size: 56, weight: .black))
                    .foregroundStyle(.white)
            }
            .rotation3DEffect(.degrees(rotation), axis: (x: 1, y: 0, z: 0))
            .animation(.easeInOut(duration: 0.6), value: rotation)

            Text(result ?? "Naciśnij rzut, aby rozpocząć")
                .font(.title3)
                .foregroundStyle(.secondary)

            Text("Orzeł: \(stats.heads) • Reszka: \(stats.tails)")
                .font(.subheadline)
                .monospacedDigit()

            Button {
                flip()
            } label: {
                Label("Rzuć monetą", systemImage: "dollarsign.circle")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.orange)
            .padding(.horizontal)

            Spacer()
        }
        .padding(.top)
        .navigationTitle("Moneta")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var coinLabel: String {
        guard let result else { return "?" }
        return result == "Orzeł" ? "O" : "R"
    }

    private func flip() {
        rotation += 1080
        let isHeads = Bool.random()
        result = isHeads ? "Orzeł" : "Reszka"
        if isHeads {
            stats.heads += 1
        } else {
            stats.tails += 1
        }
        Store.save(stats, key: "everything.coin")
    }
}
