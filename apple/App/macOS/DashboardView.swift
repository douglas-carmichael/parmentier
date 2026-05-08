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
            VStack(spacing: 18) {
                HStack(alignment: .top, spacing: 18) {
                    tileSlot(at: 0, lang: lang).frame(maxWidth: .infinity)
                    tileSlot(at: 1, lang: lang).frame(maxWidth: .infinity)
                    tileSlot(at: 2, lang: lang).frame(maxWidth: .infinity)
                }
                HStack(alignment: .top, spacing: 18) {
                    tileSlot(at: 3, lang: lang).frame(maxWidth: .infinity)
                    tileSlot(at: 4, lang: lang).frame(maxWidth: .infinity)
                    tileSlot(at: 5, lang: lang).frame(maxWidth: .infinity)
                }
            }
            .padding(20)
        }
        .preferredColorScheme(.dark)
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
