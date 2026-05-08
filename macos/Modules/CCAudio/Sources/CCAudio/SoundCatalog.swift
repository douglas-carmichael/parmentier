import Foundation

/// Identifies a pre-recorded MP3 jingle bundled with the app.
public struct SoundID: Hashable, Sendable, ExpressibleByStringLiteral {
    public let rawValue: String
    public init(_ raw: String) { self.rawValue = raw }
    public init(stringLiteral value: String) { self.rawValue = value }
}

/// Static catalog of every bundled jingle, mapped to its resource path.
public enum SoundCatalog {

    // SFX
    public static let notif: SoundID = "notif"
    public static let systemNotif: SoundID = "system"
    public static let sncfMusic: SoundID = "sncf_soir"
    public static let sncfAnnonce: SoundID = "sncf_annonce"
    public static let ratpMusic: SoundID = "RATP_matin."

    // Events / lifecycle
    public static let manger: SoundID = "eat"
    public static let bye: SoundID = "bye"
    public static let stopSystem: SoundID = "goodbye"
    public static let wakingUp: SoundID = "waking_up."
    public static let goodDay: SoundID = "good-bye"
    public static let breakfast: SoundID = "breakfast"
    public static let go: SoundID = "go"
    public static let hello: SoundID = "hello"
    public static let homework: SoundID = "homework"
    public static let noHomework: SoundID = "no_homework"

    // Weather
    public static let meteoToday: SoundID = "meteo/today-meteo"
    public static let meteoTomorrow: SoundID = "meteo/meteo-demain"
    public static let minimalTemp: SoundID = "meteo/minimal-temp"
    public static let maximalTemp: SoundID = "meteo/max-temp"
    public static let sunny: SoundID = "meteo/sun"
    public static let sunCloud: SoundID = "meteo/sun-cloud"
    public static let cloudy: SoundID = "meteo/cloudy"
    public static let rainy: SoundID = "meteo/rainy"
    public static let snow: SoundID = "meteo/snow"
    public static let storms: SoundID = "meteo/storms"
    public static let thunderWarn: SoundID = "meteo/thunder-warn"
    public static let windWarn: SoundID = "meteo/wind-warn"

    // Calendar
    public static let noEvents: SoundID = "events/no_event"
    public static let events: SoundID = "events/event_in"
    public static let eventInOneHour: SoundID = "events/1 heure"
    public static let eventInTwoHours: SoundID = "events/2 hours"
    public static let eventInThreeHours: SoundID = "events/3 hours"
    public static let eventInFourHours: SoundID = "events/4 hours"

    /// Hour jingle for a given slot, e.g. `7h`, `7h30`.
    public static func hour(_ key: String) -> SoundID {
        SoundID("hours/\(key)")
    }

    /// Temperature delta jingle: pass an integer °C value, returns e.g. `meteo/15d`.
    public static func tempDegrees(_ celsius: Int) -> SoundID? {
        guard (-25...25).contains(celsius) else { return nil }
        if celsius == 0 { return SoundID("meteo/-0d") }
        if celsius == 25 { return SoundID("meteo/+25d") }
        return SoundID("meteo/\(celsius)d")
    }
}
