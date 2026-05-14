import SwiftUI
import PCore
import PDashboardUI

struct DashboardView: View {
    @EnvironmentObject var env: AppEnvironment
    @Environment(\.palette) private var palette
    @State private var dropTargetIndex: Int?

    private var order: [TileKind] { env.settings.tileOrder }

    var body: some View {
        let lang = env.settings.language
        ZStack {
            palette.background.ignoresSafeArea()
            if order.isEmpty {
                emptyState(lang: lang)
            } else {
                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: 18), count: 3),
                    spacing: 18
                ) {
                    ForEach(order.indices, id: \.self) { index in
                        tileSlot(at: index, lang: lang)
                    }
                }
                .padding(20)
            }
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private func emptyState(lang: AppLanguage) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "square.grid.2x2")
                .font(.system(size: 56))
                .foregroundStyle(palette.secondary)
            Text(lang == .french ? "Aucune tuile activée" : "No tiles enabled")
                .font(.title2)
                .foregroundStyle(palette.secondary)
            Text(lang == .french
                 ? "Activez des tuiles depuis Réglages → Général."
                 : "Enable tiles from Settings → General.")
                .font(.callout)
                .foregroundStyle(palette.secondary)
        }
    }

    @ViewBuilder
    private func tileSlot(at index: Int, lang: AppLanguage) -> some View {
        let kind = order[index]
        tileView(for: kind, lang: lang)
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(palette.accent, lineWidth: 2)
                    .opacity(dropTargetIndex == index ? 1 : 0)
            )
            .draggable(kind.rawValue)
            .dropDestination(for: String.self) { items, _ in
                guard let dropped = items.first,
                      let droppedKind = TileKind(rawValue: dropped),
                      droppedKind != kind else { return false }
                withAnimation(.easeInOut(duration: 0.3)) {
                    swapTiles(droppedKind, with: kind)
                }
                return true
            } isTargeted: { targeted in
                withAnimation(.easeInOut(duration: 0.15)) {
                    dropTargetIndex = targeted ? index : (dropTargetIndex == index ? nil : dropTargetIndex)
                }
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
        case .video:
            VideoTile(
                feed: env.videoFeeds.first,
                language: lang,
                muteForAnnouncement: env.center.isPlaying
            )
        case .rss:
            RSSTile(feed: env.rssFeed, language: lang)
        }
    }

    private func swapTiles(_ a: TileKind, with b: TileKind) {
        var newOrder = env.settings.tileOrder
        guard let indexA = newOrder.firstIndex(of: a),
              let indexB = newOrder.firstIndex(of: b) else { return }
        newOrder.swapAt(indexA, indexB)
        env.settings.tileOrder = newOrder
    }
}
