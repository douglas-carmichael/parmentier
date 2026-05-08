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

            VStack(spacing: 32) {
                if order.isEmpty {
                    emptyState(lang: lang)
                } else {
                    LazyVGrid(
                        columns: Array(repeating: GridItem(.flexible(), spacing: 32), count: 3),
                        spacing: 32
                    ) {
                        ForEach(order, id: \.self) { kind in
                            tileView(for: kind, lang: lang)
                                .focusSection()
                        }
                    }
                }

                Button {
                    showSettings = true
                } label: {
                    Label(
                        env.settings.language == .french ? "Réglages" : "Settings",
                        systemImage: "gearshape.fill"
                    )
                    .font(.system(size: 20, weight: .medium))
                }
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
    private func emptyState(lang: AppLanguage) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "square.grid.2x2")
                .font(.system(size: 80))
                .foregroundStyle(palette.secondary)
            Text(lang == .french ? "Aucune tuile activée" : "No tiles enabled")
                .font(.title)
                .foregroundStyle(palette.secondary)
            Text(lang == .french
                 ? "Ouvrez Réglages pour activer des tuiles."
                 : "Open Settings to enable tiles.")
                .font(.title3)
                .foregroundStyle(palette.secondary)
        }
        .frame(maxHeight: .infinity)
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
        case .video:
            VideoTile(
                feed: env.videoFeeds.first,
                language: lang,
                muteForAnnouncement: env.center.isPlaying
            )
        }
    }
}
