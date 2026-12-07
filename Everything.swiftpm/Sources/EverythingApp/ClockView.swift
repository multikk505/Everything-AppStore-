import SwiftUI

struct ClockView: View {
    private enum Mode: String, CaseIterable {
        case clock = "Zegar"
        case stopwatch = "Stoper"
        case timer = "Minutnik"
    }

    @State private var mode: Mode = .clock

    var body: some View {
        VStack(spacing: 0) {
            Picker("Tryb", selection: $mode) {
                ForEach(Mode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            .padding()

            switch mode {
            case .clock: ClockTab()
            case .stopwatch: StopwatchTab()
            case .timer: TimerTab()
            }
        }
        .navigationTitle("Zegar")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct AnalogClock: View {
    let date: Date

    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = min(size.width, size.height) / 2 - 6

            context.stroke(
                Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)),
                with: .color(.primary),
                lineWidth: 3
            )

            for i in 0..<60 {
                let angle = Double(i) / 60 * 2 * .pi - .pi / 2
                let isMajor = i % 5 == 0
                var tick = Path()
                tick.move(to: handPoint(center, radius, angle))
                tick.addLine(to: handPoint(center, radius - (isMajor ? 12 : 6), angle))
                context.stroke(tick, with: .color(.primary.opacity(isMajor ? 1 : 0.3)), lineWidth: isMajor ? 3 : 1)
            }

            let components = Calendar.current.dateComponents([.hour, .minute, .second], from: date)
            let second = Double(components.second ?? 0)
            let minute = Double(components.minute ?? 0) + second / 60
            let hour = Double(components.hour ?? 0) % 12 + minute / 60

            drawHand(&context, center: center, radius: radius * 0.5, fraction: hour / 12, lineWidth: 6, color: .primary)
            drawHand(&context, center: center, radius: radius * 0.75, fraction: minute / 60, lineWidth: 4, color: .primary)
            drawHand(&context, center: center, radius: radius * 0.85, fraction: second / 60, lineWidth: 2, color: .red)

            context.fill(
                Path(ellipseIn: CGRect(x: center.x - 5, y: center.y - 5, width: 10, height: 10)),
                with: .color(.red)
            )
        }
        .aspectRatio(1, contentMode: .fit)
    }

    private func handPoint(_ center: CGPoint, _ radius: CGFloat, _ angle: Double) -> CGPoint {
        CGPoint(x: center.x + CGFloat(cos(angle)) * radius, y: center.y + CGFloat(sin(angle)) * radius)
    }

    private func drawHand(_ context: inout GraphicsContext, center: CGPoint, radius: CGFloat, fraction: Double, lineWidth: CGFloat, color: Color) {
        let angle = fraction * 2 * .pi - .pi / 2
        var path = Path()
        path.move(to: center)
        path.addLine(to: handPoint(center, radius, angle))
        context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
    }
}

private struct ClockTab: View {
    private let timer = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()
    @State private var now = Date()

    private let zones: [(city: String, id: String)] = [
        ("Warszawa", "Europe/Warsaw"),
        ("Londyn", "Europe/London"),
        ("Nowy Jork", "America/New_York"),
        ("Los Angeles", "America/Los_Angeles"),
        ("Tokio", "Asia/Tokyo")
    ]

    var body: some View {
        VStack(spacing: 16) {
            AnalogClock(date: now)
                .frame(maxWidth: 240)
                .padding(.horizontal)

            Text(now, style: .time)
                .font(.system(size: 44, weight: .thin).monospacedDigit())

            List {
                ForEach(zones, id: \.id) { zone in
                    HStack {
                        Text(zone.city)
                        Spacer()
                        Text(timeString(now, zone: zone.id))
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
        .onReceive(timer) { now = $0 }
    }

    private func timeString(_ date: Date, zone: String) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.timeZone = TimeZone(identifier: zone)
        return formatter.string(from: date)
    }
}

private struct StopwatchTab: View {
    private let timer = Timer.publish(every: 0.05, on: .main, in: .common).autoconnect()

    @State private var now = Date()
    @State private var isRunning = false
    @State private var startedAt: Date?
    @State private var accumulated: TimeInterval = 0
    @State private var laps: [TimeInterval] = []

    private var elapsed: TimeInterval {
        accumulated + (startedAt.map { now.timeIntervalSince($0) } ?? 0)
    }

    var body: some View {
        VStack(spacing: 24) {
            Text(format(elapsed))
                .font(.system(size: 52, weight: .thin).monospacedDigit())
                .padding(.top, 32)

            HStack(spacing: 40) {
                Button {
                    if isRunning {
                        accumulated += startedAt.map { now.timeIntervalSince($0) } ?? 0
                        isRunning = false
                    } else {
                        startedAt = Date()
                        isRunning = true
                    }
                } label: {
                    circleButton(isRunning ? "Stop" : "Start", color: isRunning ? .red : .green)
                }

                Button {
                    if isRunning {
                        let previous = laps.first ?? 0
                        laps.insert(elapsed - previous, at: 0)
                    } else {
                        accumulated = 0
                        startedAt = nil
                        laps = []
                    }
                } label: {
                    circleButton(isRunning ? "Runda" : "Reset", color: .gray)
                }
            }

            if !laps.isEmpty {
                List {
                    ForEach(laps.indices, id: \.self) { index in
                        HStack {
                            Text("Runda \(laps.count - index)")
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text(format(laps[index]))
                                .monospacedDigit()
                        }
                    }
                }
                .listStyle(.plain)
            }
            Spacer()
        }
        .onReceive(timer) { now = $0 }
    }

    private func format(_ time: TimeInterval) -> String {
        String(format: "%02d:%02d.%02d", Int(time) / 60, Int(time) % 60, Int(time * 100) % 100)
    }

    private func circleButton(_ title: String, color: Color) -> some View {
        Text(title)
            .font(.callout.bold())
            .foregroundStyle(.white)
            .frame(width: 92, height: 92)
            .background(Circle().fill(color))
    }
}

private struct TimerTab: View {
    private let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()

    @State private var minutes = 5
    @State private var seconds = 0
    @State private var endDate: Date?
    @State private var pausedRemaining: TimeInterval?
    @State private var finished = false
    @State private var now = Date()

    private var isRunning: Bool { endDate != nil }

    private var remaining: TimeInterval {
        if let end = endDate { return max(0, end.timeIntervalSince(now)) }
        if let paused = pausedRemaining { return paused }
        return TimeInterval(minutes * 60 + seconds)
    }

    var body: some View {
        VStack(spacing: 28) {
            if isRunning || pausedRemaining != nil {
                Text(format(remaining))
                    .font(.system(size: 56, weight: .thin).monospacedDigit())
                    .padding(.top, 32)
            } else {
                HStack(spacing: 8) {
                    Picker("Minuty", selection: $minutes) {
                        ForEach(0..<60, id: \.self) { Text("\($0) min").tag($0) }
                    }
                    .pickerStyle(.wheel)
                    .frame(maxWidth: .infinity)

                    Picker("Sekundy", selection: $seconds) {
                        ForEach(0..<60, id: \.self) { Text("\($0) s").tag($0) }
                    }
                    .pickerStyle(.wheel)
                    .frame(maxWidth: .infinity)
                }
                .frame(maxHeight: 180)
            }

            HStack(spacing: 32) {
                if isRunning {
                    Button {
                        pausedRemaining = remaining
                        endDate = nil
                    } label: {
                        circleButton("Pauza", color: .orange)
                    }
                } else if pausedRemaining != nil {
                    Button {
                        endDate = now.addingTimeInterval(remaining)
                        pausedRemaining = nil
                    } label: {
                        circleButton("Wznów", color: .green)
                    }
                } else {
                    Button {
                        let total = TimeInterval(minutes * 60 + seconds)
                        guard total > 0 else { return }
                        endDate = now.addingTimeInterval(total)
                    } label: {
                        circleButton("Start", color: .green)
                    }
                }

                Button {
                    endDate = nil
                    pausedRemaining = nil
                } label: {
                    circleButton("Reset", color: .gray)
                }
            }

            Spacer()
        }
        .onReceive(timer) { date in
            now = date
            if let end = endDate, end.timeIntervalSince(date) <= 0 {
                endDate = nil
                pausedRemaining = nil
                finished = true
            }
        }
        .alert("Czas minął! ⏰", isPresented: $finished) {
            Button("OK", role: .cancel) {}
        }
    }

    private func format(_ time: TimeInterval) -> String {
        String(format: "%02d:%02d", Int(time) / 60, Int(time) % 60)
    }

    private func circleButton(_ title: String, color: Color) -> some View {
        Text(title)
            .font(.callout.bold())
            .foregroundStyle(.white)
            .frame(width: 92, height: 92)
            .background(Circle().fill(color))
    }
}
