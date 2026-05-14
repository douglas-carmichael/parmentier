import Foundation
import PCore
import PHomework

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
    public enum RSSSource: String, Codable, CaseIterable, Identifiable {
        case mock, live
        public var id: String { rawValue }
        public var displayName: String {
            switch self { case .mock: return "Mock"; case .live: return "Live" }
        }
    }

    public var language: AppLanguage
    public var doNotDisturb: Bool
    public var showSeconds: Bool
    public var locationName: String
    public var latitude: Double
    public var longitude: Double
    public var weatherSource: WeatherSource
    public var calendarSource: CalendarSource
    public var homeworkSource: HomeworkSource
    public var tileOrder: [TileKind]
    public var ecoleDirecteUsername: String
    public var ecoleDirectePasswordRef: String  // keychain key (placeholder)
    public var videoFeeds: [VideoFeed]
    public var rssSource: RSSSource
    public var rssFeedURL: String

    public init(
        language: AppLanguage,
        doNotDisturb: Bool,
        showSeconds: Bool,
        locationName: String,
        latitude: Double,
        longitude: Double,
        weatherSource: WeatherSource,
        calendarSource: CalendarSource,
        homeworkSource: HomeworkSource,
        tileOrder: [TileKind] = TileKind.defaultOrder,
        ecoleDirecteUsername: String,
        ecoleDirectePasswordRef: String,
        videoFeeds: [VideoFeed] = [],
        rssSource: RSSSource = .mock,
        rssFeedURL: String = ""
    ) {
        self.language = language
        self.doNotDisturb = doNotDisturb
        self.showSeconds = showSeconds
        self.locationName = locationName
        self.latitude = latitude
        self.longitude = longitude
        self.weatherSource = weatherSource
        self.calendarSource = calendarSource
        self.homeworkSource = homeworkSource
        self.tileOrder = tileOrder
        self.ecoleDirecteUsername = ecoleDirecteUsername
        self.ecoleDirectePasswordRef = ecoleDirectePasswordRef
        self.videoFeeds = videoFeeds
        self.rssSource = rssSource
        self.rssFeedURL = rssFeedURL
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        language = try c.decode(AppLanguage.self, forKey: .language)
        doNotDisturb = try c.decode(Bool.self, forKey: .doNotDisturb)
        showSeconds = try c.decodeIfPresent(Bool.self, forKey: .showSeconds) ?? false
        locationName = try c.decode(String.self, forKey: .locationName)
        latitude = try c.decode(Double.self, forKey: .latitude)
        longitude = try c.decode(Double.self, forKey: .longitude)
        weatherSource = try c.decode(WeatherSource.self, forKey: .weatherSource)
        calendarSource = try c.decode(CalendarSource.self, forKey: .calendarSource)
        homeworkSource = try c.decode(HomeworkSource.self, forKey: .homeworkSource)
        let decoded = try c.decodeIfPresent([TileKind].self, forKey: .tileOrder) ?? TileKind.defaultOrder
        // tileOrder now encodes both the visible set and its order; previous
        // versions required all kinds to be present, so legacy data is still
        // accepted as-is.
        tileOrder = decoded
        ecoleDirecteUsername = try c.decode(String.self, forKey: .ecoleDirecteUsername)
        ecoleDirectePasswordRef = try c.decode(String.self, forKey: .ecoleDirectePasswordRef)
        videoFeeds = try c.decodeIfPresent([VideoFeed].self, forKey: .videoFeeds) ?? []
        rssSource = try c.decodeIfPresent(RSSSource.self, forKey: .rssSource) ?? .mock
        rssFeedURL = try c.decodeIfPresent(String.self, forKey: .rssFeedURL) ?? ""
    }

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
        showSeconds: false,
        locationName: "Lille",
        latitude: 50.6292,
        longitude: 3.0573,
        weatherSource: .mock,
        calendarSource: .eventKit,
        homeworkSource: .mock,
        ecoleDirecteUsername: "",
        ecoleDirectePasswordRef: ""
    )

    private static let defaultsKey = "parmentier.settings.v1"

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
