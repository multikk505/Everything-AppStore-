import SwiftUI

struct DiceView: View {
    @State private var values: [Int] = [3, 5]
    @State private var diceCount = 2
    @State private var rotation = 0.0

    var body: some View {
        VStack(spacing: 32) {
            Picker("Liczba kostek", selection: $diceCount) {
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
        .onChange(of: diceCount) { _ in
            values = (0..<diceCount).map { _ in Int.random(in: 1...6) }
        }
    }

    private func roll() {
        rotation += 720
        values = (0..<diceCount).map { _ in Int.random(in: 1...6) }
    }

    private func dieSymbol(_ value: Int) -> String {
        Character(UnicodeScalar(0x2680 + value - 1).map(Character.init) ?? "🎲").description
    }
}

struct CoinView: View {
    @State private var result: String?
    @State private var heads = 0
    @State private var tails = 0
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

            Text("Orzeł: \(heads) • Reszka: \(tails)")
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
            heads += 1
        } else {
            tails += 1
        }
    }
}
