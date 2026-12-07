import SwiftUI
import UIKit

struct PasswordGeneratorView: View {
    @State private var length = 16.0
    @State private var useUppercase = true
    @State private var useDigits = true
    @State private var useSymbols = true
    @State private var password = ""

    var body: some View {
        VStack(spacing: 20) {
            Text(password.isEmpty ? "—" : password)
                .font(.system(.title3, design: .monospaced).bold())
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .minimumScaleFactor(0.6)
                .padding()
                .frame(maxWidth: .infinity, minHeight: 110)
                .cardBackground()

            Button {
                UIPasteboard.general.string = password
            } label: {
                Label("Kopiuj", systemImage: "doc.on.doc")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .disabled(password.isEmpty)

            VStack(alignment: .leading, spacing: 16) {
                Text("Długość: \(Int(length))")
                Slider(value: $length, in: 8...40, step: 1)
                Toggle("Wielkie litery (A-Z)", isOn: $useUppercase)
                Toggle("Cyfry (0-9)", isOn: $useDigits)
                Toggle("Znaki specjalne (!@#)", isOn: $useSymbols)
            }
            .padding()
            .cardBackground()

            Button {
                generate()
            } label: {
                Label("Generuj", systemImage: "arrow.clockwise")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.purple)

            Spacer()
        }
        .padding()
        .navigationTitle("Generator haseł")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: generate)
    }

    private func generate() {
        var charset = "abcdefghijklmnopqrstuvwxyz"
        if useUppercase { charset += "ABCDEFGHIJKLMNOPQRSTUVWXYZ" }
        if useDigits { charset += "0123456789" }
        if useSymbols { charset += "!@#$%^&*-_=+?" }
        let chars = Array(charset)
        password = String((0..<Int(length)).map { _ in chars.randomElement()! })
    }
}
