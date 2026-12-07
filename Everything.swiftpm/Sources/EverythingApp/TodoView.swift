import SwiftUI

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
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
        .navigationTitle("Lista zadań")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: items) { _ in
            Store.save(items, key: "everything.todos")
        }
    }

    private func add() {
        let title = draft.trimmingCharacters(in: .whitespaces)
        guard !title.isEmpty else { return }
        items.insert(TodoItem(title: title), at: 0)
        draft = ""
    }
}
