// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "BankDesignSystem",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "BankDesignSystem", targets: ["BankDesignSystem"])
    ],
    dependencies: [
        // Símbolos do Material, do Google. Só `Icons.swift` conhece esta biblioteca.
        .package(url: "https://github.com/Vaberer/Google-Material-Design-Icons-Swift", exact: "2.0.0")
    ],
    targets: [
        .target(
            name: "BankDesignSystem",
            dependencies: [
                .product(name: "GoogleMaterialDesignIcons", package: "Google-Material-Design-Icons-Swift")
            ],
            resources: [.process("Resources")]
        ),
        .testTarget(name: "BankDesignSystemTests", dependencies: ["BankDesignSystem"])
    ]
)
