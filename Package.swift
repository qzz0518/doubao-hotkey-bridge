// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "DoubaoHotkeyBridge",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "doubao-hotkey-bridge", targets: ["DoubaoHotkeyBridge"])
    ],
    targets: [
        .executableTarget(
            name: "DoubaoHotkeyBridge",
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("ApplicationServices"),
                .linkedFramework("Carbon")
            ]
        )
    ]
)
