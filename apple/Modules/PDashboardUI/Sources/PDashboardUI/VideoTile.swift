import SwiftUI
import AVKit
import PCore

/// Renders a single live video feed inside a dashboard tile. Mutes itself
/// while a half-hour announcement is playing so feed audio doesn't fight TTS.
public struct VideoTile: View {
    public let feed: VideoFeed?
    public let language: AppLanguage
    public let muteForAnnouncement: Bool
    @Environment(\.palette) private var palette
    @State private var player: AVPlayer?

    public init(feed: VideoFeed?, language: AppLanguage, muteForAnnouncement: Bool) {
        self.feed = feed
        self.language = language
        self.muteForAnnouncement = muteForAnnouncement
    }

    public var body: some View {
        Tile(title: title, icon: "play.rectangle.fill") {
            if let player {
                VideoPlayer(player: player)
                    .aspectRatio(16.0/9.0, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            } else {
                placeholder
            }
        }
        .onAppear { configurePlayer() }
        .onDisappear { player?.pause() }
        .onChange(of: feed) { _, _ in configurePlayer() }
        .onChange(of: muteForAnnouncement) { _, mute in
            applyMute(mute)
        }
    }

    private var title: String {
        if let label = feed?.label, !label.isEmpty { return label }
        return language == .french ? "Vidéo" : "Video"
    }

    @ViewBuilder
    private var placeholder: some View {
        VStack(spacing: 8) {
            Image(systemName: "play.rectangle")
                .font(.system(size: 48))
                .foregroundStyle(palette.secondary)
            Text(language == .french ? "Aucun flux configuré" : "No feed configured")
                .foregroundStyle(palette.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func configurePlayer() {
        guard let feed, let url = feed.url else {
            player?.pause()
            player = nil
            return
        }
        let new = AVPlayer(url: url)
        new.isMuted = feed.prefersMuted || muteForAnnouncement
        new.allowsExternalPlayback = false
        new.play()
        self.player = new
    }

    private func applyMute(_ mute: Bool) {
        guard let player, let feed else { return }
        player.isMuted = feed.prefersMuted || mute
    }
}
