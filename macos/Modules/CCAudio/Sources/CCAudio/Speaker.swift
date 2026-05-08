import Foundation
import AVFoundation
import CCCore

/// Async TTS wrapper around `AVSpeechSynthesizer`.
public final class Speaker: NSObject, @unchecked Sendable {
    private let synth = AVSpeechSynthesizer()
    private var continuation: CheckedContinuation<Void, Never>?
    private let lock = NSLock()

    public override init() {
        super.init()
        synth.delegate = self
    }

    /// Speak `text` in the given language, returning when speech finishes.
    /// - Parameter rate: 0...1, defaults to system rate (~0.5).
    public func speak(_ text: String,
                      language: AppLanguage,
                      rate: Float = AVSpeechUtteranceDefaultSpeechRate,
                      pitch: Float = 1.0) async {
        guard !text.isEmpty else { return }
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = rate
        utterance.pitchMultiplier = pitch
        utterance.voice = preferredVoice(for: language)
        await withCheckedContinuation { (cont: CheckedContinuation<Void, Never>) in
            lock.lock()
            self.continuation = cont
            lock.unlock()
            synth.speak(utterance)
        }
    }

    public func stop() {
        synth.stopSpeaking(at: .immediate)
    }

    private func preferredVoice(for language: AppLanguage) -> AVSpeechSynthesisVoice? {
        let tag = language.voiceLocale
        // Prefer enhanced/premium quality if available.
        let voices = AVSpeechSynthesisVoice.speechVoices().filter { $0.language == tag }
        if let premium = voices.first(where: { $0.quality == .premium }) { return premium }
        if let enhanced = voices.first(where: { $0.quality == .enhanced }) { return enhanced }
        return voices.first ?? AVSpeechSynthesisVoice(language: tag)
    }
}

extension Speaker: AVSpeechSynthesizerDelegate {
    public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        finish()
    }
    public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        finish()
    }
    private func finish() {
        lock.lock()
        let cont = continuation
        continuation = nil
        lock.unlock()
        cont?.resume()
    }
}
