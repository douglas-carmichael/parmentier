import Foundation
import PCore

/// Bilingual UI labels used by the dashboard.
public enum UIStrings {
    public static func weather(_ lang: AppLanguage) -> String { lang == .french ? "Météo" : "Weather" }
    public static func today(_ lang: AppLanguage) -> String { lang == .french ? "Aujourd'hui" : "Today" }
    public static func tomorrow(_ lang: AppLanguage) -> String { lang == .french ? "Demain" : "Tomorrow" }
    public static func events(_ lang: AppLanguage) -> String { lang == .french ? "Événements" : "Events" }
    public static func homework(_ lang: AppLanguage) -> String { lang == .french ? "Devoirs" : "Homework" }
    public static func nothing(_ lang: AppLanguage) -> String { lang == .french ? "Rien à signaler." : "Nothing to report." }
    public static func loading(_ lang: AppLanguage) -> String { lang == .french ? "Chargement…" : "Loading…" }
    public static func nextAnnouncement(_ lang: AppLanguage) -> String { lang == .french ? "Prochaine annonce" : "Next announcement" }
    public static func minutes(_ lang: AppLanguage) -> String { lang == .french ? "min" : "min" }
    public static func feelsLike(_ lang: AppLanguage) -> String { lang == .french ? "Ressenti" : "Feels like" }
    public static func wind(_ lang: AppLanguage) -> String { lang == .french ? "Vent" : "Wind" }
    public static func humidity(_ lang: AppLanguage) -> String { lang == .french ? "Humidité" : "Humidity" }
    public static func playNow(_ lang: AppLanguage) -> String { lang == .french ? "Annoncer maintenant" : "Announce now" }
    public static func doNotDisturb(_ lang: AppLanguage) -> String { lang == .french ? "Ne pas déranger" : "Do not disturb" }
    public static func languagePicker(_ lang: AppLanguage) -> String { lang == .french ? "Langue" : "Language" }
    public static func dueToday(_ lang: AppLanguage) -> String { lang == .french ? "Pour aujourd'hui" : "Due today" }
    public static func dueTomorrow(_ lang: AppLanguage) -> String { lang == .french ? "Pour demain" : "Due tomorrow" }
    public static func dueOn(_ date: String, _ lang: AppLanguage) -> String { lang == .french ? "Pour le \(date)" : "Due \(date)" }
    public static func at(_ time: String, _ lang: AppLanguage) -> String { lang == .french ? "à \(time)" : "at \(time)" }
    public static func news(_ lang: AppLanguage) -> String { lang == .french ? "Actualités" : "News" }
    public static func noNews(_ lang: AppLanguage) -> String { lang == .french ? "Aucune actualité." : "No news." }
}
