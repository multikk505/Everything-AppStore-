import SwiftUI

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

            Text("Przesuń palcem, aby łączyć kafelki. Osiągnij 2048!")
                .font(.footnote)
                .foregroundStyle(.secondary)

            Button("Nowa gra") {
                newGame()
            }
            .buttonStyle(.borderedProminent)
            .tint(.orange)
        }
        .padding(.top)
        .navigationTitle("2048")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if board.allSatisfy({ $0.allSatisfy { $0 == 0 } }) {
                newGame()
            }
        }
        .onChange(of: score) { newValue in
            if newValue > best {
                best = newValue
                Store.save(best, key: "everything.2048.best")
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
        spawnTile()
        checkEnd()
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
