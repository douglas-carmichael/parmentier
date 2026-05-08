import Foundation
import CCCore

/// Bilingual phrase generator for spoken announcements. Pure functions —
/// no I/O, easily testable.
public enum Phrases {

    // MARK: - Time

    public static func timeIs(slot: TimeSlot, in lang: AppLanguage) -> String {
        switch lang {
        case .french:
            return slot.minute == 0
                ? "Il est \(slot.hour) heures."
                : "Il est \(slot.hour) heures \(slot.minute)."
        case .english:
            let hour12 = slot.hour > 12 ? slot.hour - 12 : (slot.hour == 0 ? 12 : slot.hour)
            let suffix = slot.hour < 12 ? "AM" : "PM"
            return slot.minute == 0
                ? "It is \(hour12) \(suffix)."
                : "It is \(hour12):\(String(format: "%02d", slot.minute)) \(suffix)."
        }
    }

    // MARK: - Greetings

    public static func morningGreeting(in lang: AppLanguage) -> String {
        lang == .french
            ? "Bonjour ! Voici votre briefing du matin."
            : "Good morning! Here is your morning briefing."
    }

    public static func haveAGoodDay(in lang: AppLanguage) -> String {
        lang == .french
            ? "Passez une excellente journée."
            : "Have an excellent day."
    }

    public static func nightFarewell(in lang: AppLanguage) -> String {
        lang == .french
            ? "Bonsoir ! Voici le récapitulatif avant la nuit."
            : "Good evening. Here is the summary before the night."
    }

    public static func goodNight(in lang: AppLanguage) -> String {
        lang == .french
            ? "Bonne nuit, et à demain."
            : "Good night, see you tomorrow."
    }

    public static func lunchReminder(in lang: AppLanguage) -> String {
        lang == .french
            ? "C'est l'heure de manger ! Bon appétit."
            : "It's time to eat. Enjoy your meal."
    }

    public static func dinnerReminder(in lang: AppLanguage) -> String {
        lang == .french
            ? "L'heure du dîner approche."
            : "Dinner time is approaching."
    }

    // MARK: - Weather

    public static func weatherSummary(_ s: WeatherSnapshot,
                                      kind: WeatherSummaryKind,
                                      in lang: AppLanguage) -> String {
        let temp = Int(s.temperature.value.rounded())
        let condition = s.condition.label(lang)
        let minStr = s.minTemperature.map { "\(Int($0.value.rounded()))" }
        let maxStr = s.maxTemperature.map { "\(Int($0.value.rounded()))" }

        switch (lang, kind) {
        case (.french, .today):
            var sentence = "Aujourd'hui, le temps est \(condition), avec \(temp) degrés."
            if let mn = minStr, let mx = maxStr {
                sentence += " Températures entre \(mn) et \(mx) degrés."
            }
            return sentence
        case (.french, .tomorrow):
            var sentence = "Demain, prévoir un temps \(condition)."
            if let mn = minStr, let mx = maxStr {
                sentence += " Températures entre \(mn) et \(mx) degrés."
            }
            return sentence
        case (.english, .today):
            var sentence = "Today's weather is \(condition), currently \(temp) degrees Celsius."
            if let mn = minStr, let mx = maxStr {
                sentence += " Temperatures between \(mn) and \(mx) degrees."
            }
            return sentence
        case (.english, .tomorrow):
            var sentence = "Tomorrow's forecast: \(condition)."
            if let mn = minStr, let mx = maxStr {
                sentence += " Temperatures between \(mn) and \(mx) degrees."
            }
            return sentence
        }
    }

    public enum WeatherSummaryKind: Sendable { case today, tomorrow }

    // MARK: - Events

    public static func noEvents(in lang: AppLanguage) -> String {
        lang == .french
            ? "Aucun événement prévu prochainement."
            : "No events scheduled in the near future."
    }

    public static func eventList(_ events: [CalendarEvent], in lang: AppLanguage) -> String {
        let max = 3
        let head = events.prefix(max)
        let extra = events.count - head.count
        let intro = lang == .french
            ? (events.count == 1 ? "Vous avez un événement à venir : " : "Vous avez \(events.count) événements à venir. ")
            : (events.count == 1 ? "You have one upcoming event: " : "You have \(events.count) upcoming events. ")
        let body = head.map { describe($0, in: lang) }.joined(separator: ". ")
        let tail = extra > 0
            ? (lang == .french ? " Et \(extra) autres." : " And \(extra) more.")
            : ""
        return intro + body + "." + tail
    }

    public static func imminentEvent(_ event: CalendarEvent, in lang: AppLanguage) -> String {
        let f = DateFormatter()
        f.locale = lang.locale
        f.timeStyle = .short
        let when = f.string(from: event.startDate)
        return lang == .french
            ? "Rappel : \(event.title) à \(when)."
            : "Reminder: \(event.title) at \(when)."
    }

    private static func describe(_ event: CalendarEvent, in lang: AppLanguage) -> String {
        let f = DateFormatter()
        f.locale = lang.locale
        f.dateStyle = .none
        f.timeStyle = .short
        let when = f.string(from: event.startDate)
        return lang == .french
            ? "\(event.title) à \(when)"
            : "\(event.title) at \(when)"
    }

    // MARK: - Homework

    public static func noHomework(in lang: AppLanguage) -> String {
        lang == .french
            ? "Aucun devoir en attente. Profitez bien."
            : "No pending homework. Enjoy."
    }

    public static func homeworkList(_ items: [HomeworkItem], in lang: AppLanguage) -> String {
        let max = 3
        let head = items.prefix(max)
        let extra = items.count - head.count
        let intro = lang == .french
            ? (items.count == 1 ? "Vous avez un devoir à faire : " : "Vous avez \(items.count) devoirs à faire. ")
            : (items.count == 1 ? "You have one homework item: " : "You have \(items.count) homework items. ")
        let body = head.map { describeHomework($0, in: lang) }.joined(separator: ". ")
        let tail = extra > 0
            ? (lang == .french ? " Et \(extra) autres." : " And \(extra) more.")
            : ""
        return intro + body + "." + tail
    }

    private static func describeHomework(_ hw: HomeworkItem, in lang: AppLanguage) -> String {
        let f = DateFormatter()
        f.locale = lang.locale
        f.dateStyle = .medium
        f.timeStyle = .none
        let due = f.string(from: hw.dueDate)
        return lang == .french
            ? "\(hw.subject) — \(hw.title), pour le \(due)"
            : "\(hw.subject) — \(hw.title), due \(due)"
    }
}
