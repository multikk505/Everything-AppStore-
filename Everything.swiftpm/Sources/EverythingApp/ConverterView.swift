import SwiftUI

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

struct ConverterView: View {
    @State private var categoryIndex = 0
    @State private var fromUnitIndex = 0
    @State private var toUnitIndex = 1
    @State private var input = "1"

    private var category: ConversionCategory { ConversionCategory.all[categoryIndex] }
    private var value: Double { Double(input.replacingOccurrences(of: ",", with: ".")) ?? 0 }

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
            Picker("Kategoria", selection: $categoryIndex) {
                ForEach(ConversionCategory.all.indices, id: \.self) { index in
                    Label(ConversionCategory.all[index].name, systemImage: ConversionCategory.all[index].icon)
                        .tag(index)
                }
            }
            .pickerStyle(.menu)

            VStack(spacing: 16) {
                HStack {
                    TextField("Wartość", text: $input)
                        .keyboardType(.decimalPad)
                        .font(.title2.bold())
                    Picker("Z", selection: $fromUnitIndex) {
                        ForEach(category.units.indices, id: \.self) { Text(category.units[$0]).tag($0) }
                    }
                    .pickerStyle(.menu)
                }

                Image(systemName: "arrow.up.arrow.down")
                    .foregroundStyle(.secondary)

                HStack {
                    Text(format(result))
                        .font(.title2.bold().monospacedDigit())
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                    Spacer()
                    Picker("Na", selection: $toUnitIndex) {
                        ForEach(category.units.indices, id: \.self) { Text(category.units[$0]).tag($0) }
                    }
                    .pickerStyle(.menu)
                }
            }
            .padding()
            .cardBackground()
            .padding(.horizontal)

            Text("\(input) \(category.units[fromUnitIndex]) = \(format(result)) \(category.units[toUnitIndex])")
                .font(.footnote)
                .foregroundStyle(.secondary)

            Spacer()
        }
        .padding(.top)
        .navigationTitle("Przelicznik")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: categoryIndex) { _ in
            fromUnitIndex = 0
            toUnitIndex = min(1, category.units.count - 1)
        }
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
