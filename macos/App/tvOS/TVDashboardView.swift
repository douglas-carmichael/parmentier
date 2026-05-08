import SwiftUI
import CCCore
import CCDashboardUI

struct TVDashboardView: View {
    @EnvironmentObject var env: AppEnvironment
    @Environment(\.palette) private var palette
    @State private var showSettings = false

    var body: some View {
        let lang = env.settings.language
        ZStack {
            palette.background.ignoresSafeArea()

            HStack(alignment: .top, spacing: 32) {
                // Left: clock + status
                VStack(spacing: 32) {
                    Tile {
                        ClockTile(date: env.now, language: lang, showSeconds: env.settings.showSeconds)
                    }
                    .frame(maxHeight: 480)
                    StatusTile(
                        nextSlot: env.center.nextScheduledSlot,
                        lastAnnouncement: env.center.lastAnnouncementDate,
                        isPlaying: env.center.isPlaying,
                        language: lang,
                        onAnnounceNow: { env.announceNow() }
                    )
                }
                .frame(maxWidth: .infinity)
                .focusSection()

                // Middle: weather
                VStack(spacing: 32) {
                    WeatherTile(
                        snapshot: env.currentWeather,
                        tomorrow: env.tomorrowWeather,
                        language: lang
                    )
                    Spacer()
                    Button {
                        showSettings = true
                    } label: {
                        Label(
                            env.settings.language == .french ? "Réglages" : "Settings",
                            systemImage: "gearshape.fill"
                        )
                        .font(.system(size: 20, weight: .medium))
                    }
                }
                .frame(maxWidth: .infinity)
                .focusSection()

                // Right: events + homework
                VStack(spacing: 32) {
                    EventsTile(events: env.events, language: lang)
                    HomeworkTile(items: env.homework, language: lang)
                }
                .frame(maxWidth: .infinity)
                .focusSection()
            }
            .padding(60)
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showSettings) {
            TVSettingsView()
                .environmentObject(env)
        }
    }
}
