// swift-tools-version:6.0
import PackageDescription
let package = Package(name: "Cart", platforms: [.macOS(.v14)], products: [.library(name: "Cart", targets: ["Cart"])], targets: [.target(name: "Cart"), .testTarget(name: "ItemTests", dependencies: ["Cart"]), .testTarget(name: "KnownTests", dependencies: ["Cart"]), .testTarget(name: "PassTests", dependencies: ["Cart"])], swiftLanguageModes: [.v5])
