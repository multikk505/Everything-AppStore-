import SwiftUI

struct BillSplitterView: View {
    @State private var amountText = "100"
    @State private var people = 2
    @State private var tipPercent = 10.0

    private var amount: Double { Double(amountText.replacingOccurrences(of: ",", with: ".")) ?? 0 }
    private var tip: Double { amount * tipPercent / 100 }
    private var total: Double { amount + tip }
    private var perPerson: Double { total / Double(max(people, 1)) }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                card {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Kwota rachunku")
                            .font(.headline)
                        TextField("0", text: $amountText)
                            .keyboardType(.decimalPad)
                            .font(.system(size: 40, weight: .bold))
                    }
                }

                card {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Napiwek: \(Int(tipPercent))%")
                            .font(.headline)
                        Slider(value: $tipPercent, in: 0...30, step: 1)
                        Text("\(format(tip)) zł")
                            .foregroundStyle(.secondary)
                    }
                }

                card {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Liczba osób")
                            .font(.headline)
                        Stepper("\(people) \(people == 1 ? "osoba" : people < 5 ? "osoby" : "osób")", value: $people, in: 1...30)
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

    private func card<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content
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
