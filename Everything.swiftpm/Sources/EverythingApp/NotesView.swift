import SwiftUI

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
                Section("Treść") {
                    TextField("Zacznij pisać…", text: $text, axis: .vertical)
                        .lineLimit(6...)
                }
            }
            .navigationTitle("Notatka")
            .navigationBarTitleDisplayMode(.inline)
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
