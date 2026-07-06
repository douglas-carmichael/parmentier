import SwiftUI

@main
struct ParmentierApp: App {
    @StateObject private var env = AppEnvironment()

    init() {
        let settings = AppSettings.load()
        let code = settings.language == .french ? "fr" : "en"
        UserDefaults.standard.set([code], forKey: "AppleLanguages")
    }

    var body: some Scene {
        Window("Parmentier", id: "dashboard") {
            DashboardView()
                .environmentObject(env)
                .frame(minWidth: 1200, minHeight: 700)
                .onAppear { env.bootstrap() }
                .onDisappear { env.shutdown() }
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1440, height: 900)
        .windowResizability(.contentMinSize)
        .commands {
            CommandGroup(replacing: .undoRedo) {}
            CommandGroup(replacing: .pasteboard) {}
            CommandGroup(replacing: .textEditing) {}
        }

        Settings {
            SettingsView()
                .environmentObject(env)
        }
    }
}
