import SwiftUI

@main
struct CentralComputerTVApp: App {
    @StateObject private var env = AppEnvironment()

    var body: some Scene {
        WindowGroup {
            TVDashboardView()
                .environmentObject(env)
                .onAppear { env.bootstrap() }
                .onDisappear { env.shutdown() }
        }
    }
}
