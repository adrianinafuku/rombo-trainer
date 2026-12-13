import SwiftUI

@main
struct PatadaApp: App {
    @StateObject private var engine = MotionEngine()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(engine)
        }
    }
}
