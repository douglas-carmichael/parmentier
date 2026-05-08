import Foundation

/// A snapshot of all data available at the moment an announcement is composed.
public struct AnnouncementContext: Sendable {
    public let date: Date
    public let slot: TimeSlot
    public let currentWeather: WeatherSnapshot?
    public let tomorrowWeather: WeatherSnapshot?
    public let upcomingEvents: [CalendarEvent]
    public let pendingHomework: [HomeworkItem]

    public init(
        date: Date,
        slot: TimeSlot,
        currentWeather: WeatherSnapshot? = nil,
        tomorrowWeather: WeatherSnapshot? = nil,
        upcomingEvents: [CalendarEvent] = [],
        pendingHomework: [HomeworkItem] = []
    ) {
        self.date = date
        self.slot = slot
        self.currentWeather = currentWeather
        self.tomorrowWeather = tomorrowWeather
        self.upcomingEvents = upcomingEvents
        self.pendingHomework = pendingHomework
    }
}

/// User-facing settings consumed by the scheduler & announcement composer.
public struct AnnouncementPolicy: Sendable {
    /// Slot at which the system "wakes up" with full briefing.
    public let morningSlot: TimeSlot
    /// Slot at which the system "goes to sleep" with closing briefing.
    public let nightSlot: TimeSlot
    /// Slot at which the lunch reminder fires.
    public let lunchSlot: TimeSlot?
    /// Slot at which the dinner reminder fires.
    public let dinnerSlot: TimeSlot?
    /// If true, no announcements are emitted regardless of time.
    public let doNotDisturb: Bool

    public init(
        morningSlot: TimeSlot = TimeSlot(hour: 7, minute: 0)!,
        nightSlot: TimeSlot = TimeSlot(hour: 23, minute: 0)!,
        lunchSlot: TimeSlot? = TimeSlot(hour: 12, minute: 30),
        dinnerSlot: TimeSlot? = TimeSlot(hour: 21, minute: 30),
        doNotDisturb: Bool = false
    ) {
        self.morningSlot = morningSlot
        self.nightSlot = nightSlot
        self.lunchSlot = lunchSlot
        self.dinnerSlot = dinnerSlot
        self.doNotDisturb = doNotDisturb
    }

    public static let `default` = AnnouncementPolicy()
}
