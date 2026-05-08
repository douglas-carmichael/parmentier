import Foundation

/// Languages supported by the dashboard and voice announcements.
public enum AppLanguage: String, Sendable, CaseIterable, Codable, Identifiable {
    case french = "fr"
    case english = "en"

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .french: return "Français"
        case .english: return "English"
        }
    }

    /// BCP-47 locale tag for `AVSpeechSynthesisVoice`.
    public var voiceLocale: String {
        switch self {
        case .french: return "fr-FR"
        case .english: return "en-US"
        }
    }

    public var locale: Locale {
        Locale(identifier: rawValue)
    }

    /// True when bundled French MP3 jingles are appropriate for spoken content.
    /// (SFX jingles like notif/sncf/ratp remain language-neutral.)
    public var usesBundledSpeech: Bool {
        self == .french
    }
}

/// A minimal, framework-agnostic bilingual string.
public struct Bilingual: Sendable, Hashable {
    public let fr: String
    public let en: String
    public init(fr: String, en: String) {
        self.fr = fr
        self.en = en
    }
    public func callAsFunction(_ language: AppLanguage) -> String {
        switch language {
        case .french: return fr
        case .english: return en
        }
    }
}
