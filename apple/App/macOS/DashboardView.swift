import SwiftUI
import PCore
import PDashboardUI

struct DashboardView: View {
    @EnvironmentObject var env: AppEnvironment
    @Environment(\.palette) private var palette
    @State private var dropTargetIndex: Int?
    @State private var tileToRemove: TileKind?

    private var order: [TileKind] { env.settings.tileOrder }

    /// Tiles not currently shown — offered in the "add tile" context menu.
    private var addableTiles: [TileKind] {
        TileKind.allCases.filter { !order.contains($0) }
    }

    var body: some View {
        let lang = env.settings.language
        ZStack {
            // The background fills the whole window and sits beneath the grid,
            // so a secondary (two-finger) click on any vacant area — including
            // the space below the last row — surfaces the "add tile" menu.
            palette.background
                .ignoresSafeArea()
                .contextMenu { addTileMenu(lang: lang) }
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
        .confirmationDialog(
            removeConfirmationTitle(for: tileToRemove, lang: lang),
            isPresented: Binding(
                get: { tileToRemove != nil },
                set: { if !$0 { tileToRemove = nil } }
            ),
            presenting: tileToRemove
        ) { kind in
            Button(role: .destructive) {
                removeTile(kind)
            } label: {
                Text(lang == .french ? "Retirer" : "Remove")
            }
            Button(role: .cancel) {
                tileToRemove = nil
            } label: {
                Text(lang == .french ? "Annuler" : "Cancel")
            }
        }
    }

    @ViewBuilder
    private func addTileMenu(lang: AppLanguage) -> some View {
        if addableTiles.isEmpty {
            Text(lang == .french ? "Toutes les tuiles sont affichées" : "All tiles are shown")
        } else {
            Section(lang == .french ? "Ajouter une tuile" : "Add a tile") {
                ForEach(addableTiles) { kind in
                    Button {
                        addTile(kind)
                    } label: {
                        Label(kind.displayName(lang), systemImage: kind.icon)
                    }
                }
            }
        }
    }

    private func removeConfirmationTitle(for kind: TileKind?, lang: AppLanguage) -> String {
        guard let kind else { return "" }
        let name = kind.displayName(lang)
        return lang == .french
            ? "Retirer la tuile « \(name) » ?"
            : "Remove the “\(name)” tile?"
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
            .contextMenu {
                Button(role: .destructive) {
                    tileToRemove = kind
                } label: {
                    Label(
                        lang == .french ? "Retirer cette tuile" : "Remove this tile",
                        systemImage: "trash"
                    )
                }
            }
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

    private func addTile(_ kind: TileKind) {
        var newOrder = env.settings.tileOrder
        guard !newOrder.contains(kind) else { return }
        newOrder.append(kind)
        withAnimation(.easeInOut(duration: 0.25)) {
            env.settings.tileOrder = newOrder
        }
    }

    private func removeTile(_ kind: TileKind) {
        var newOrder = env.settings.tileOrder
        newOrder.removeAll { $0 == kind }
        withAnimation(.easeInOut(duration: 0.25)) {
            env.settings.tileOrder = newOrder
        }
        tileToRemove = nil
    }
}
