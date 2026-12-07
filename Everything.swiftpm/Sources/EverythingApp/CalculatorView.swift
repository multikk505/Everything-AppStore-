import SwiftUI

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
            HStack {
                Spacer()
                Text(display)
                    .font(.system(size: 56, weight: .light).monospacedDigit())
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                    .foregroundStyle(.primary)
            }
            .padding(.horizontal)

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
        .navigationTitle("Kalkulator")
        .navigationBarTitleDisplayMode(.inline)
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
