import SwiftUI
import AVKit
import AVFoundation
import PCore
#if os(macOS)
import AppKit
#else
import UIKit
#endif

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
                PlayerLayerView(player: player)
                    .aspectRatio(16.0/9.0, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .allowsHitTesting(false)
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

#if os(macOS)
private struct PlayerLayerView: NSViewRepresentable {
    let player: AVPlayer

    func makeNSView(context: Context) -> PlayerContainerView {
        let view = PlayerContainerView()
        view.playerLayer.player = player
        view.playerLayer.videoGravity = .resizeAspect
        return view
    }

    func updateNSView(_ nsView: PlayerContainerView, context: Context) {
        if nsView.playerLayer.player !== player {
            nsView.playerLayer.player = player
        }
    }
}

final class PlayerContainerView: NSView {
    let playerLayer = AVPlayerLayer()

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer = CALayer()
        layer?.addSublayer(playerLayer)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layout() {
        super.layout()
        playerLayer.frame = bounds
    }
}
#else
private struct PlayerLayerView: UIViewRepresentable {
    let player: AVPlayer

    func makeUIView(context: Context) -> PlayerContainerView {
        let view = PlayerContainerView()
        view.playerLayer.player = player
        view.playerLayer.videoGravity = .resizeAspect
        return view
    }

    func updateUIView(_ uiView: PlayerContainerView, context: Context) {
        if uiView.playerLayer.player !== player {
            uiView.playerLayer.player = player
        }
    }
}

final class PlayerContainerView: UIView {
    override static var layerClass: AnyClass { AVPlayerLayer.self }
    var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }
}
#endif
