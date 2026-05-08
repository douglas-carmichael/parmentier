import Foundation
import CCCore
import CCAudio

/// Top-level orchestration: at every half-hour boundary, build a context
/// from the providers, compose an announcement, and play it. UI-friendly
/// (`@MainActor`, `@Published` state).
@MainActor
public final class AnnouncementCenter: ObservableObject {

    // Configuration
    @Published public var policy: AnnouncementPolicy
    @Published public var language: AppLanguage

    // Live state
    @Published public private(set) var lastAnnouncedSlot: TimeSlot?
    @Published public private(set) var lastAnnouncementDate: Date?
    @Published public private(set) var nextScheduledSlot: TimeSlot?
    @Published public private(set) var isPlaying: Bool = false

    // Dependencies
    private let weather: any WeatherProviding
    private let calendar: any CalendarProviding
    private let homework: any HomeworkProviding
    private let player: AnnouncementPlayer

    private var clock: HalfHourClock?
    private var currentTask: Task<Void, Never>?

    public init(
        policy: AnnouncementPolicy = .default,
        language: AppLanguage = .french,
        weather: any WeatherProviding,
        calendar: any CalendarProviding,
        homework: any HomeworkProviding,
        player: AnnouncementPlayer = AnnouncementPlayer()
    ) {
        self.policy = policy
        self.language = language
        self.weather = weather
        self.calendar = calendar
        self.homework = homework
        self.player = player
    }

    public func start() {
        stop()
        let clock = HalfHourClock { [weak self] slot, date in
            guard let self else { return }
            self.handleTick(slot: slot, date: date)
        }
        clock.start()
        self.clock = clock
        updateNextScheduledSlot()
    }

    public func stop() {
        clock?.stop()
        clock = nil
        currentTask?.cancel()
        currentTask = nil
        Task { await player.stop() }
        isPlaying = false
    }

    /// Manually trigger an announcement for the given slot (defaults to current).
    public func triggerNow(slot overrideSlot: TimeSlot? = nil) {
        let slot = overrideSlot ?? TimeSlot(date: Date()) ?? TimeSlot(hour: 12, minute: 0)!
        handleTick(slot: slot, date: Date())
    }

    // MARK: - Internal

    private func handleTick(slot: TimeSlot, date: Date) {
        // Range guard: only announce between morning and night slots inclusive.
        guard slot >= policy.morningSlot && slot <= policy.nightSlot else {
            updateNextScheduledSlot()
            return
        }
        currentTask?.cancel()
        currentTask = Task { [weak self] in
            guard let self else { return }
            await self.runAnnouncement(slot: slot, date: date)
        }
    }

    private func runAnnouncement(slot: TimeSlot, date: Date) async {
        isPlaying = true
        defer {
            isPlaying = false
            updateNextScheduledSlot()
        }

        let ctx = await buildContext(slot: slot, date: date)
        let composer = AnnouncementComposer(policy: policy, language: language)
        let announcement = composer.compose(ctx)
        if announcement.isEmpty { return }

        lastAnnouncedSlot = slot
        lastAnnouncementDate = date

        await player.play(announcement)
    }

    private func buildContext(slot: TimeSlot, date: Date) async -> AnnouncementContext {
        async let current = try? weather.currentWeather()
        async let tomorrow = try? weather.tomorrowForecast()

        let cal = Calendar.current
        let dayStart = cal.startOfDay(for: date)
        let inThreeDays = cal.date(byAdding: .day, value: 3, to: dayStart) ?? date
        async let events = (try? calendar.events(from: date, until: inThreeDays)) ?? []

        async let hw = (try? homework.pendingHomework(from: date)) ?? []

        return await AnnouncementContext(
            date: date,
            slot: slot,
            currentWeather: current,
            tomorrowWeather: tomorrow,
            upcomingEvents: events,
            pendingHomework: hw
        )
    }

    private func updateNextScheduledSlot() {
        let now = Date()
        let next = TimeSlot.allSlots.first { slot in
            // First slot strictly after `now`
            var c = Calendar.current.dateComponents([.year, .month, .day], from: now)
            c.hour = slot.hour
            c.minute = slot.minute
            c.second = 0
            if let d = Calendar.current.date(from: c), d > now { return true }
            return false
        }
        nextScheduledSlot = next
    }
}
