import SwiftUI
import PCore
import PDashboardUI

struct TVDashboardView: View {
    @EnvironmentObject var env: AppEnvironment
    @Environment(\.palette) private var palette
    @State private var showSettings = false

    private var order: [TileKind] { env.settings.tileOrder }

    var body: some View {
        let lang = env.settings.language
        ZStack {
            palette.background.ignoresSafeArea()

            HStack(alignment: .top, spacing: 32) {
                VStack(spacing: 32) {
                    tileView(for: order[0], lang: lang)
                    tileView(for: order[1], lang: lang)
                }
                .frame(maxWidth: .infinity)
                .focusSection()

                VStack(spacing: 32) {
                    tileView(for: order[2], lang: lang)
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

                VStack(spacing: 32) {
                    tileView(for: order[3], lang: lang)
                    tileView(for: order[4], lang: lang)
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

    @ViewBuilder
    private func tileView(for kind: TileKind, lang: AppLanguage) -> some View {
        switch kind {
        case .clock:
            Tile {
                ClockTile(date: env.now, language: lang, showSeconds: env.settings.showSeconds)
            }
        case .status:
            StatusTile(
                nextSlot: env.center.nextScheduledSlot,
                lastAnnouncement: env.center.lastAnnouncementDate,
                isPlaying: env.center.isPlaying,
                language: lang,
                onAnnounceNow: { env.announceNow() }
            )
        case .weather:
            WeatherTile(
                snapshot: env.currentWeather,
                tomorrow: env.tomorrowWeather,
                language: lang
            )
        case .events:
            EventsTile(events: env.events, language: lang)
        case .homework:
            HomeworkTile(items: env.homework, language: lang)
        }
    }
}
