import SwiftUI

@main
struct ExampleApp: App {
    init() {
        guard Bundle.main.object(forInfoDictionaryKey: "API_URL") != nil else {
            fatalError("API_URL is missing from Info.plist")
        }
    }

    var body: some Scene {
        WindowGroup { Text("Hello from the simulator") }
    }
}
