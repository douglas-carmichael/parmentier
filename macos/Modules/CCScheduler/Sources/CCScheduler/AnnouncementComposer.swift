import Foundation
import CCCore
import CCAudio

/// Builds an `Announcement` (sequence of jingles + TTS) from an
/// `AnnouncementContext`, in the given language, respecting the policy.
///
/// Composition rules:
/// - Always start with the `notif` SFX
/// - At the morning slot: full briefing (RATP jingle + greeting + weather + events + homework + good day)
/// - At the night slot: closing briefing (SNCF jingle + farewell + tomorrow weather + farewell)
/// - At lunch/dinner slots: meal reminder
/// - Every other slot: announce the time, plus any imminent event in the next hour
public struct AnnouncementComposer: Sendable {

    public let policy: AnnouncementPolicy
    public let language: AppLanguage

    public init(policy: AnnouncementPolicy = .default,
                language: AppLanguage = .french) {
        self.policy = policy
        self.language = language
    }

    public func compose(_ ctx: AnnouncementContext) -> Announcement {
        if policy.doNotDisturb { return .empty }
        var steps: [AnnouncementStep] = []
        steps.append(.jingle(SoundCatalog.notif))

        let isMorning = ctx.slot == policy.morningSlot
        let isNight = ctx.slot == policy.nightSlot
        let isLunch = policy.lunchSlot.map { $0 == ctx.slot } ?? false
        let isDinner = policy.dinnerSlot.map { $0 == ctx.slot } ?? false

        // Hour announcement: prefer bundled FR jingle when available, else TTS.
        if language.usesBundledSpeech {
            steps.append(.jingle(SoundCatalog.hour(ctx.slot.soundKey)))
        } else {
            steps.append(.speak(Phrases.timeIs(slot: ctx.slot, in: language), language: language))
        }

        if isMorning {
            steps += morningSteps(ctx)
        } else if isNight {
            steps += nightSteps(ctx)
        } else {
            steps += inlineSteps(ctx)
        }

        if isLunch {
            steps.append(.jingle(SoundCatalog.systemNotif))
            if language.usesBundledSpeech {
                steps.append(.jingle(SoundCatalog.manger))
            } else {
                steps.append(.speak(Phrases.lunchReminder(in: language), language: language))
            }
        }

        if isDinner {
            if language.usesBundledSpeech {
                steps.append(.jingle(SoundCatalog.manger))
            } else {
                steps.append(.speak(Phrases.dinnerReminder(in: language), language: language))
            }
        }

        return Announcement(steps: steps)
    }

    // MARK: - Morning briefing

    private func morningSteps(_ ctx: AnnouncementContext) -> [AnnouncementStep] {
        var steps: [AnnouncementStep] = []
        steps.append(.jingle(SoundCatalog.ratpMusic))
        steps.append(.speak(Phrases.morningGreeting(in: language), language: language))
        steps += weatherSteps(ctx.currentWeather, kind: .today)
        steps += eventsSteps(ctx.upcomingEvents)
        steps += homeworkSteps(ctx.pendingHomework)
        steps.append(.speak(Phrases.haveAGoodDay(in: language), language: language))
        steps.append(.jingle(SoundCatalog.sncfAnnonce))
        return steps
    }

    // MARK: - Night briefing

    private func nightSteps(_ ctx: AnnouncementContext) -> [AnnouncementStep] {
        var steps: [AnnouncementStep] = []
        steps.append(.jingle(SoundCatalog.sncfMusic))
        steps.append(.speak(Phrases.nightFarewell(in: language), language: language))
        steps += homeworkSteps(ctx.pendingHomework)
        steps += weatherSteps(ctx.tomorrowWeather, kind: .tomorrow)
        steps.append(.speak(Phrases.goodNight(in: language), language: language))
        return steps
    }

    // MARK: - Inline (every half-hour) — only mention imminent events.

    private func inlineSteps(_ ctx: AnnouncementContext) -> [AnnouncementStep] {
        var steps: [AnnouncementStep] = []
        let now = ctx.date
        let oneHour = now.addingTimeInterval(60 * 60)
        let imminent = ctx.upcomingEvents.filter { $0.startDate > now && $0.startDate <= oneHour }
        if let next = imminent.first {
            steps.append(.speak(Phrases.imminentEvent(next, in: language), language: language))
        }
        return steps
    }

    // MARK: - Weather

    private typealias WeatherKind = Phrases.WeatherSummaryKind

    private func weatherSteps(_ snapshot: WeatherSnapshot?, kind: WeatherKind) -> [AnnouncementStep] {
        guard let s = snapshot else { return [] }
        var steps: [AnnouncementStep] = []
        if language.usesBundledSpeech {
            steps.append(.jingle(kind == .today ? SoundCatalog.meteoToday : SoundCatalog.meteoTomorrow))
            // Use TTS for the actual numbers — preserves dynamic content
            steps.append(.speak(Phrases.weatherSummary(s, kind: kind, in: language), language: language))
        } else {
            steps.append(.speak(Phrases.weatherSummary(s, kind: kind, in: language), language: language))
        }
        return steps
    }

    // MARK: - Events

    private func eventsSteps(_ events: [CalendarEvent]) -> [AnnouncementStep] {
        var steps: [AnnouncementStep] = []
        if events.isEmpty {
            if language.usesBundledSpeech {
                steps.append(.jingle(SoundCatalog.noEvents))
            } else {
                steps.append(.speak(Phrases.noEvents(in: language), language: language))
            }
        } else {
            if language.usesBundledSpeech {
                steps.append(.jingle(SoundCatalog.events))
            }
            steps.append(.speak(Phrases.eventList(events, in: language), language: language))
        }
        return steps
    }

    // MARK: - Homework

    private func homeworkSteps(_ items: [HomeworkItem]) -> [AnnouncementStep] {
        var steps: [AnnouncementStep] = []
        let pending = items.filter { !$0.done }
        if pending.isEmpty {
            if language.usesBundledSpeech {
                steps.append(.jingle(SoundCatalog.noHomework))
            } else {
                steps.append(.speak(Phrases.noHomework(in: language), language: language))
            }
        } else {
            if language.usesBundledSpeech {
                steps.append(.jingle(SoundCatalog.homework))
            }
            steps.append(.speak(Phrases.homeworkList(pending, in: language), language: language))
        }
        return steps
    }
}
