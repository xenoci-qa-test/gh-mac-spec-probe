// swift-tools-version:6.0
import PackageDescription
let package = Package(name: "Mixed", platforms: [.macOS(.v14)], products: [.library(name: "Mixed", targets: ["Mixed"])], targets: [.target(name: "Mixed"), .testTarget(name: "MixedTests", dependencies: ["Mixed"])], swiftLanguageModes: [.v5])
