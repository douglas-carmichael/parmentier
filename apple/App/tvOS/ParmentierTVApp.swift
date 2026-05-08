import SwiftUI

@main
struct ParmentierTVApp: App {
    @StateObject private var env = AppEnvironment()

    init() {
        let settings = AppSettings.load()
        let code = settings.language == .french ? "fr" : "en"
        UserDefaults.standard.set([code], forKey: "AppleLanguages")
    }

    var body: some Scene {
        WindowGroup {
            TVDashboardView()
                .environmentObject(env)
                .onAppear { env.bootstrap() }
                .onDisappear { env.shutdown() }
        }
    }
}
