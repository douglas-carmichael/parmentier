import Foundation
import Combine
import CoreLocation
import PCore
import PAudio
import PWeather
import PCalendar
import PHomework
import PScheduler
import PVideo
import PRSS

/// Top-level dependency container. Constructs all providers and the
/// announcement orchestrator. Swap concrete implementations here to use
/// real backends (WeatherKit, EventKit, Ecole Directe) vs. mocks.
@MainActor
public final class AppEnvironment: ObservableObject {

    @Published public var settings: AppSettings {
        didSet { settings.persist(); applySettings() }
    }

    public let center: AnnouncementCenter

    // Live data published for the dashboard
    @Published public private(set) var currentWeather: WeatherSnapshot?
    @Published public private(set) var tomorrowWeather: WeatherSnapshot?
    @Published public private(set) var events: [CalendarEvent] = []
    @Published public private(set) var homework: [HomeworkItem] = []
    @Published public private(set) var videoFeeds: [VideoFeed] = []
    @Published public private(set) var rssFeed: RSSFeed?
    @Published public private(set) var now: Date = Date()

    private var cancellables = Set<AnyCancellable>()
    private var refreshTimer: Timer?
    private var clockTimer: Timer?
    private var isApplyingRemoteSettings = false
    private let weatherProvider: any WeatherProviding
    private let calendarProvider: any CalendarProviding
    private let homeworkProvider: any HomeworkProviding
    private var videoProvider: any VideoFeedProviding
    private var rssProvider: any RSSProviding
    #if os(macOS)
    private var relayServer: CalendarRelayServer?
    private var settingsRelay: SettingsRelayServer?
    #else
    private var settingsClient: SettingsRelayClient?
    #endif

    public init() {
        let settings = AppSettings.load()
        self.settings = settings

        // Wire providers based on current settings — cached for the app lifetime
        let weather = AppEnvironment.makeWeather(settings: settings)
        let calendar = AppEnvironment.makeCalendar(settings: settings)
        let homework = AppEnvironment.makeHomework(settings: settings)
        let video = AppEnvironment.makeVideo(settings: settings)
        let rss = AppEnvironment.makeRSS(settings: settings)
        self.weatherProvider = weather
        self.calendarProvider = calendar
        self.homeworkProvider = homework
        self.videoProvider = video
        self.rssProvider = rss

        self.center = AnnouncementCenter(
            policy: settings.policy,
            language: settings.language,
            weather: weather,
            calendar: calendar,
            homework: homework
        )
    }

    public func bootstrap() {
        center.start()
        startClock()
        Task { await refresh() }
        startPeriodicRefresh()
        #if os(macOS)
        if settings.calendarSource == .eventKit {
            let server = CalendarRelayServer()
            server.start()
            relayServer = server
        }
        let relay = SettingsRelayServer()
        relay.onSettingsReceived = { [weak self] synced in
            Task { @MainActor in self?.applySyncedSettings(synced) }
        }
        relay.start()
        relay.publish(currentSyncedSettings)
        settingsRelay = relay
        #else
        let client = SettingsRelayClient()
        client.onSettingsReceived = { [weak self] synced in
            Task { @MainActor in self?.applySyncedSettings(synced) }
        }
        client.start()
        settingsClient = client
        #endif
    }

    public func shutdown() {
        center.stop()
        refreshTimer?.invalidate()
        clockTimer?.invalidate()
        #if os(macOS)
        relayServer?.stop()
        settingsRelay?.stop()
        #else
        settingsClient?.stop()
        #endif
    }

    public func announceNow() {
        center.triggerNow()
    }

    public func refresh() async {
        async let cw = (try? center_weather().currentWeather()) ?? nil
        async let tw = (try? center_weather().tomorrowForecast()) ?? nil
        async let ev = (try? center_calendar().events(from: Date(), until: Date().addingTimeInterval(60*60*24*3))) ?? []
        async let hw = (try? center_homework().pendingHomework(from: Date())) ?? []
        async let vf = (try? videoProvider.feeds()) ?? []
        async let rf = (try? rssProvider.fetchFeed()) ?? nil

        let (c, t, e, h, v, r) = await (cw, tw, ev, hw, vf, rf)
        self.currentWeather = c
        self.tomorrowWeather = t
        self.events = e
        self.homework = h
        self.videoFeeds = v
        self.rssFeed = r

        #if os(macOS)
        relayServer?.publish(e)
        #endif
    }

    // MARK: - Provider re-binding when settings change

    private func applySettings() {
        center.policy = settings.policy
        center.language = settings.language
        let code = settings.language == .french ? "fr" : "en"
        UserDefaults.standard.set([code], forKey: "AppleLanguages")
        videoProvider = AppEnvironment.makeVideo(settings: settings)
        rssProvider = AppEnvironment.makeRSS(settings: settings)
        Task { await refresh() }
        if !isApplyingRemoteSettings {
            #if os(macOS)
            settingsRelay?.publish(currentSyncedSettings)
            #else
            settingsClient?.publish(currentSyncedSettings)
            #endif
        }
    }

    private var currentSyncedSettings: SyncedSettings {
        SyncedSettings(
            tileOrder: settings.tileOrder,
            language: settings.language,
            showSeconds: settings.showSeconds,
            videoFeeds: settings.videoFeeds,
            rssFeedURL: settings.rssFeedURL
        )
    }

    private func applySyncedSettings(_ synced: SyncedSettings) {
        guard synced != currentSyncedSettings else { return }
        isApplyingRemoteSettings = true
        var updated = settings
        updated.tileOrder = synced.tileOrder
        updated.language = synced.language
        updated.showSeconds = synced.showSeconds
        updated.videoFeeds = synced.videoFeeds
        if !synced.rssFeedURL.isEmpty {
            updated.rssFeedURL = synced.rssFeedURL
        }
        settings = updated
        isApplyingRemoteSettings = false
    }

    private func center_weather() -> any WeatherProviding { weatherProvider }
    private func center_calendar() -> any CalendarProviding { calendarProvider }
    private func center_homework() -> any HomeworkProviding { homeworkProvider }

    private func startClock() {
        clockTimer?.invalidate()
        clockTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.now = Date() }
        }
    }

    private func startPeriodicRefresh() {
        refreshTimer?.invalidate()
        // Refresh data every 10 minutes
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 10 * 60, repeats: true) { [weak self] _ in
            Task { @MainActor in await self?.refresh() }
        }
    }

    // MARK: - Provider factory

    static func makeWeather(settings: AppSettings) -> any WeatherProviding {
        switch settings.weatherSource {
        case .mock:
            return MockWeatherProvider(locationName: settings.locationName)
        case .weatherKit:
            return WeatherKitProvider(
                latitude: settings.latitude,
                longitude: settings.longitude,
                locationName: settings.locationName
            )
        }
    }

    static func makeCalendar(settings: AppSettings) -> any CalendarProviding {
        switch settings.calendarSource {
        case .mock:
            return MockCalendarProvider(language: settings.language)
        case .eventKit:
            #if canImport(EventKit) && !os(tvOS)
            return EventKitCalendarProvider()
            #else
            return MockCalendarProvider(language: settings.language)
            #endif
        case .localRelay:
            return LocalNetworkCalendarReader()
        }
    }

    static func makeHomework(settings: AppSettings) -> any HomeworkProviding {
        switch settings.homeworkSource {
        case .mock: return MockHomeworkProvider(language: settings.language)
        case .ecoleDirecte:
            if let creds = settings.ecoleDirecteCredentials {
                return EcoleDirecteProvider(credentials: creds)
            }
            return MockHomeworkProvider(language: settings.language)
        }
    }

    static func makeVideo(settings: AppSettings) -> any VideoFeedProviding {
        if settings.videoFeeds.isEmpty {
            return MockVideoFeedProvider()
        }
        return ConfiguredVideoFeedProvider(settings.videoFeeds)
    }

    static func makeRSS(settings: AppSettings) -> any RSSProviding {
        switch settings.rssSource {
        case .mock:
            return MockRSSProvider(language: settings.language)
        case .live:
            if let url = URL(string: settings.rssFeedURL), !settings.rssFeedURL.isEmpty {
                return URLSessionRSSProvider(url: url)
            }
            return MockRSSProvider(language: settings.language)
        }
    }
}
