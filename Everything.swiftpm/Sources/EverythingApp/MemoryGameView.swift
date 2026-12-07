import SwiftUI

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
