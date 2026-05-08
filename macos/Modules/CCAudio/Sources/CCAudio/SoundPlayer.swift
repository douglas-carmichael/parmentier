import Foundation
import AVFoundation

/// Async MP3 jingle player. Resolves bundled resources by `SoundID` and
/// plays them sequentially. Thread-safe (`actor`).
public actor SoundPlayer {
    private let bundle: Bundle
    private let resourceSubdirectory: String
    private var currentPlayer: AVAudioPlayer?

    public init(bundle: Bundle = .main, resourceSubdirectory: String = "Sounds") {
        self.bundle = bundle
        self.resourceSubdirectory = resourceSubdirectory
    }

    /// Resolve the URL for a given sound identifier inside the resource
    /// bundle's `Sounds/` directory. Returns nil if missing.
    public nonisolated func url(for id: SoundID) -> URL? {
        // Strip optional leading "/" and split into components
        let parts = id.rawValue.split(separator: "/", omittingEmptySubsequences: true).map(String.init)
        guard let last = parts.last else { return nil }
        let subdir: String = {
            let trail = parts.dropLast().joined(separator: "/")
            return trail.isEmpty ? resourceSubdirectory : "\(resourceSubdirectory)/\(trail)"
        }()
        return bundle.url(forResource: last, withExtension: "mp3", subdirectory: subdir)
    }

    /// Play a single jingle and return when playback finishes (or fails).
    public func play(_ id: SoundID) async {
        guard let url = url(for: id) else {
            CCAudioLog.warn("Missing sound: \(id.rawValue)")
            return
        }
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            currentPlayer = player
            player.prepareToPlay()
            await withCheckedContinuation { (cont: CheckedContinuation<Void, Never>) in
                let delegate = PlaybackDelegate { cont.resume() }
                player.delegate = delegate
                // Retain the delegate for the duration of playback.
                objc_setAssociatedObject(player, &PlaybackDelegate.assocKey, delegate, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                if !player.play() { cont.resume() }
            }
        } catch {
            CCAudioLog.warn("Sound playback failed for \(id.rawValue): \(error)")
        }
    }

    /// Play multiple jingles back-to-back.
    public func play(sequence: [SoundID]) async {
        for id in sequence { await play(id) }
    }

    /// Stop any in-flight playback immediately.
    public func stop() {
        currentPlayer?.stop()
        currentPlayer = nil
    }
}

private final class PlaybackDelegate: NSObject, AVAudioPlayerDelegate {
    static var assocKey: UInt8 = 0
    let onFinish: () -> Void
    init(onFinish: @escaping () -> Void) { self.onFinish = onFinish }
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        onFinish()
    }
    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        onFinish()
    }
}
