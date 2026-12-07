import SwiftUI

struct TicTacToeView: View {
    private static let winLines = [
        [0, 1, 2], [3, 4, 5], [6, 7, 8],
        [0, 3, 6], [1, 4, 7], [2, 5, 8],
        [0, 4, 8], [2, 4, 6]
    ]

    @State private var board: [String?] = Array(repeating: nil, count: 9)
    @State private var playerTurn = true
    @State private var xScore = 0
    @State private var oScore = 0
    @State private var draws = 0
    @State private var message = "Twój ruch (X)"

    private var gameOver: Bool {
        Self.winner(of: board) != nil || !board.contains(nil)
    }

    var body: some View {
        VStack(spacing: 24) {
            Text(message)
                .font(.headline)

            Grid(horizontalSpacing: 8, verticalSpacing: 8) {
                ForEach(0..<3, id: \.self) { row in
                    GridRow {
                        ForEach(0..<3, id: \.self) { col in
                            let index = row * 3 + col
                            Button {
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
                    }
                }
            }
            .padding(.horizontal)

            HStack(spacing: 24) {
                scoreLabel("Ty (X)", xScore, color: .blue)
                scoreLabel("Remisy", draws, color: .secondary)
                scoreLabel("AI (O)", oScore, color: .red)
            }

            Button("Nowa runda") {
                resetBoard()
            }
            .buttonStyle(.bordered)
        }
        .padding()
        .navigationTitle("Kółko i krzyżyk")
        .navigationBarTitleDisplayMode(.inline)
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
            return true
        }
        if !board.contains(nil) {
            draws += 1
            message = "Remis 🤝"
            return true
        }
        return false
    }

    private func resetBoard() {
        board = Array(repeating: nil, count: 9)
        playerTurn = true
        message = "Twój ruch (X)"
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
