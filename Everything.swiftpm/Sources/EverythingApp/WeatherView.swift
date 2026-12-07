import SwiftUI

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
    @State private var city = "Warszawa"

    var body: some View {
        let weather = MockWeather.forCity(city)
        let lowest = weather.daily.map(\.min).min() ?? 0
        let highest = weather.daily.map(\.max).max() ?? 1

        ScrollView {
            VStack(spacing: 16) {
                Picker("Miasto", selection: $city) {
                    ForEach(MockWeather.cities, id: \.self) { Text($0).tag($0) }
                }
                .pickerStyle(.menu)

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

                HStack(spacing: 16) {
                    Label("\(weather.humidity)%", systemImage: "humidity")
                        .font(.headline)
                    Spacer()
                    Label(String(format: "%.1f m/s", weather.windSpeed), systemImage: "wind")
                        .font(.headline)
                }
                .padding()
                .cardBackground()

                VStack(alignment: .leading, spacing: 12) {
                    Text("Prognoza godzinowa")
                        .font(.headline)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 20) {
                            ForEach(weather.hourly) { hour in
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
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardBackground()

                VStack(alignment: .leading, spacing: 14) {
                    Text("Prognoza 7-dniowa")
                        .font(.headline)
                    ForEach(weather.daily) { day in
                        HStack(spacing: 8) {
                            Text(day.name)
                                .frame(width: 92, alignment: .leading)
                            Image(systemName: day.symbol)
                                .frame(width: 30)
                            Text("\(Int(day.min.rounded()))°")
                                .foregroundStyle(.secondary)
                                .frame(width: 38)
                            GeometryReader { proxy in
                                let offset = max(0, min(1, (day.min - lowest) / max(highest - lowest, 1)))
                                let width = max(0.1, min(1, (day.max - day.min) / max(highest - lowest, 1)))
                                ZStack(alignment: .leading) {
                                    Capsule().fill(Color.primary.opacity(0.1))
                                    Capsule()
                                        .fill(LinearGradient(colors: [.cyan, .orange], startPoint: .leading, endPoint: .trailing))
                                        .frame(width: proxy.size.width * width)
                                        .offset(x: proxy.size.width * offset)
                                }
                            }
                            .frame(height: 6)
                            Text("\(Int(day.max.rounded()))°")
                                .frame(width: 38, alignment: .trailing)
                        }
                        .font(.subheadline)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardBackground()
            }
            .padding()
        }
        .navigationTitle("Pogoda")
        .navigationBarTitleDisplayMode(.inline)
    }
}
