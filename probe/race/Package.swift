// swift-tools-version: 5.9
import PackageDescription
let package = Package(name: "Race", targets: [.target(name: "Race"), .testTarget(name: "RaceTests", dependencies: ["Race"])])
