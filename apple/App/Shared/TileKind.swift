import Foundation
import PCore

public enum TileKind: String, Codable, CaseIterable, Identifiable, Equatable {
    case clock, status, weather, events, homework, video, rss
    public var id: String { rawValue }

    public static let defaultOrder: [TileKind] = [.clock, .status, .weather, .events, .homework, .video, .rss]

    public var icon: String {
        switch self {
        case .clock: return "clock"
        case .status: return "speaker.wave.2"
        case .weather: return "cloud.sun"
        case .events: return "calendar"
        case .homework: return "book.closed"
        case .video: return "play.rectangle"
        case .rss: return "newspaper"
        }
    }

    public func displayName(_ language: AppLanguage) -> String {
        switch self {
        case .clock: return language == .french ? "Horloge" : "Clock"
        case .status: return language == .french ? "Prochaine annonce" : "Next announcement"
        case .weather: return language == .french ? "Météo" : "Weather"
        case .events: return language == .french ? "Événements" : "Events"
        case .homework: return language == .french ? "Devoirs" : "Homework"
        case .video: return language == .french ? "Vidéo" : "Video"
        case .rss: return language == .french ? "Actualités" : "News"
        }
    }
}
