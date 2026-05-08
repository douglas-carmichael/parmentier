import SwiftUI
import CCCore
import CCDashboardUI

struct DashboardView: View {
    @EnvironmentObject var env: AppEnvironment
    @Environment(\.palette) private var palette

    var body: some View {
        let lang = env.settings.language
        ZStack {
            palette.background.ignoresSafeArea()
            HStack(alignment: .top, spacing: 18) {
                // Left column: clock + status
                VStack(spacing: 18) {
                    Tile {
                        ClockTile(date: env.now, language: lang, showSeconds: env.settings.showSeconds)
                    }
                    .frame(maxHeight: 320)

                    StatusTile(
                        nextSlot: env.center.nextScheduledSlot,
                        lastAnnouncement: env.center.lastAnnouncementDate,
                        isPlaying: env.center.isPlaying,
                        language: lang,
                        onAnnounceNow: { env.announceNow() }
                    )
                }
                .frame(maxWidth: .infinity)

                // Middle column: weather
                WeatherTile(
                    snapshot: env.currentWeather,
                    tomorrow: env.tomorrowWeather,
                    language: lang
                )
                .frame(maxWidth: .infinity)

                // Right column: events + homework
                VStack(spacing: 18) {
                    EventsTile(events: env.events, language: lang)
                    HomeworkTile(items: env.homework, language: lang)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(20)
        }
        .preferredColorScheme(.dark)
    }
}
