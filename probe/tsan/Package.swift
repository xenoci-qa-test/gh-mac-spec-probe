// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Repro",
    platforms: [.macOS("26.0")],
    dependencies: [.package(url: "https://github.com/apple/swift-certificates.git", exact: "1.21.0")],
    targets: [
        .target(name: "ReproLib", dependencies: [.product(name: "X509", package: "swift-certificates")]),
        .testTarget(name: "ReproTests", dependencies: ["ReproLib", .product(name: "X509", package: "swift-certificates")]),
    ]
)
