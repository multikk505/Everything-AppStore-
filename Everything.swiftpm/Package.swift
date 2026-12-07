// swift-tools-version: 5.7

import PackageDescription
import AppleProductTypes

let package = Package(
    name: "Everything",
    platforms: [
        .iOS("16.0")
    ],
    products: [
        .iOSApplication(
            name: "Everything",
            targets: ["EverythingApp"],
            bundleIdentifier: "com.multikk505.everything",
            displayVersion: "1.0",
            bundleVersion: "1",
            appIcon: .placeholder(icon: .stars),
            accentColor: .presetColor(.purple),
            supportedDeviceFamilies: [
                .pad,
                .phone
            ],
            supportedInterfaceOrientations: [
                .portrait,
                .landscapeRight,
                .landscapeLeft,
                .portraitUpsideDown(.when(deviceFamilies: [.pad]))
            ]
        )
    ],
    targets: [
        .executableTarget(
            name: "EverythingApp",
            path: "Sources/EverythingApp"
        )
    ]
)
