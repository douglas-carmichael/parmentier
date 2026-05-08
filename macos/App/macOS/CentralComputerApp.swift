import SwiftUI

@main
struct CentralComputerApp: App {
    @StateObject private var env = AppEnvironment()

    init() {
        let settings = AppSettings.load()
        let code = settings.language == .french ? "fr" : "en"
        UserDefaults.standard.set([code], forKey: "AppleLanguages")
    }

    var body: some Scene {
        WindowGroup("Central Computer") {
            DashboardView()
                .environmentObject(env)
                .frame(minWidth: 1200, minHeight: 700)
                .onAppear { env.bootstrap() }
                .onDisappear { env.shutdown() }
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)

        Settings {
            SettingsView()
                .environmentObject(env)
        }
    }
}
