import SwiftUI

@main
struct ProbeApp: App {
    @State private var taps = 0

    var body: some Scene {
        WindowGroup {
            VStack {
                Text("taps-\(taps)").accessibilityIdentifier("count")
                Button("add") { taps += 1 }.accessibilityIdentifier("add")
            }
        }
    }
}
