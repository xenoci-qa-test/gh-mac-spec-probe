// swift-tools-version: 5.9
import PackageDescription
let package = Package(name: "Shop", platforms: [.macOS(.v14)], products: [.library(name: "Consumer", targets: ["Consumer"])], targets: [
    .target(name: "Geometry"),
    .target(name: "Consumer", dependencies: ["Geometry"]),
])
