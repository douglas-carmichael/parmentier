import Foundation
import CCCore

/// A single step within an announcement: either play a bundled MP3 jingle,
/// speak a string via TTS, or pause for a duration.
public enum AnnouncementStep: Sendable {
    case jingle(SoundID)
    case speak(String, language: AppLanguage)
    case pause(seconds: Double)
}

/// An ordered list of steps composing one announcement.
public struct Announcement: Sendable {
    public let steps: [AnnouncementStep]
    public init(steps: [AnnouncementStep]) { self.steps = steps }

    public static let empty = Announcement(steps: [])
    public var isEmpty: Bool { steps.isEmpty }
}

/// Plays an `Announcement` end-to-end by combining `SoundPlayer` and `Speaker`.
/// Cancellable via `Task`.
public final class AnnouncementPlayer: @unchecked Sendable {
    private let sounds: SoundPlayer
    private let speaker: Speaker

    public init(sounds: SoundPlayer = SoundPlayer(), speaker: Speaker = Speaker()) {
        self.sounds = sounds
        self.speaker = speaker
    }

    public func play(_ announcement: Announcement) async {
        for step in announcement.steps {
            if Task.isCancelled { break }
            switch step {
            case .jingle(let id):
                await sounds.play(id)
            case .speak(let text, let language):
                await speaker.speak(text, language: language)
            case .pause(let seconds):
                let nanos = UInt64(max(0, seconds) * 1_000_000_000)
                try? await Task.sleep(nanoseconds: nanos)
            }
        }
    }

    public func stop() async {
        await sounds.stop()
        speaker.stop()
    }
}
