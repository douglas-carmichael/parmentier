import Foundation
import CCCore
import CCHomework

public struct AppSettings: Codable {
    public enum WeatherSource: String, Codable, CaseIterable, Identifiable {
        case mock, weatherKit
        public var id: String { rawValue }
        public var displayName: String {
            switch self { case .mock: return "Mock"; case .weatherKit: return "WeatherKit" }
        }
    }
    public enum CalendarSource: String, Codable, CaseIterable, Identifiable {
        case mock, eventKit, localRelay
        public var id: String { rawValue }
        public var displayName: String {
            switch self {
            case .mock: return "Mock"
            case .eventKit: return "EventKit"
            case .localRelay: return "Local Network"
            }
        }
    }
    public enum HomeworkSource: String, Codable, CaseIterable, Identifiable {
        case mock, ecoleDirecte
        public var id: String { rawValue }
        public var displayName: String {
            switch self { case .mock: return "Mock"; case .ecoleDirecte: return "Ecole Directe" }
        }
    }

    public var language: AppLanguage
    public var doNotDisturb: Bool
    public var locationName: String
    public var latitude: Double
    public var longitude: Double
    public var weatherSource: WeatherSource
    public var calendarSource: CalendarSource
    public var homeworkSource: HomeworkSource
    public var ecoleDirecteUsername: String
    public var ecoleDirectePasswordRef: String  // keychain key (placeholder)

    public var policy: AnnouncementPolicy {
        AnnouncementPolicy(doNotDisturb: doNotDisturb)
    }

    public var ecoleDirecteCredentials: EcoleDirecteProvider.Credentials? {
        guard !ecoleDirecteUsername.isEmpty, !ecoleDirectePasswordRef.isEmpty else { return nil }
        // In production, look up password in Keychain. For now we treat the
        // ref string as the password directly to keep the demo runnable.
        return .init(username: ecoleDirecteUsername, password: ecoleDirectePasswordRef)
    }

    public static let `default` = AppSettings(
        language: .french,
        doNotDisturb: false,
        locationName: "Lille",
        latitude: 50.6292,
        longitude: 3.0573,
        weatherSource: .mock,
        calendarSource: .eventKit,
        homeworkSource: .mock,
        ecoleDirecteUsername: "",
        ecoleDirectePasswordRef: ""
    )

    private static let defaultsKey = "centralcomputer.settings.v1"

    public static func load() -> AppSettings {
        guard let data = UserDefaults.standard.data(forKey: defaultsKey),
              let decoded = try? JSONDecoder().decode(AppSettings.self, from: data) else {
            return .default
        }
        return decoded
    }

    public func persist() {
        if let data = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(data, forKey: Self.defaultsKey)
        }
    }
}
