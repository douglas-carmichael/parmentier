import Foundation

// MARK: - Provider protocols

public protocol WeatherProviding: Sendable {
    /// Returns the current/today weather snapshot.
    func currentWeather() async throws -> WeatherSnapshot
    /// Returns the forecast snapshot for tomorrow (daily summary).
    func tomorrowForecast() async throws -> WeatherSnapshot
}

public protocol CalendarProviding: Sendable {
    /// Returns events between `from` and `until`, sorted by start date ascending.
    func events(from: Date, until: Date) async throws -> [CalendarEvent]
    /// Requests system permission if needed. Returns true on success.
    func requestAccess() async throws -> Bool
}

public protocol HomeworkProviding: Sendable {
    /// Returns pending homework items due on or after `from`, sorted by due date.
    func pendingHomework(from: Date) async throws -> [HomeworkItem]
}

public protocol VideoFeedProviding: Sendable {
    /// Returns the configured live video feeds in display priority order.
    func feeds() async throws -> [VideoFeed]
}

public protocol RSSProviding: Sendable {
    /// Fetches and parses the configured RSS/Atom feed. Items are returned
    /// newest-first; implementations may cap the count.
    func fetchFeed() async throws -> RSSFeed
}

// MARK: - Provider errors

public enum ProviderError: Error, Sendable {
    case notAuthorized
    case notConfigured(String)
    case network(String)
    case decoding(String)
    case other(String)
}
