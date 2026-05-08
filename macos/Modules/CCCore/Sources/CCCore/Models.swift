import Foundation

// MARK: - Weather

public enum WeatherCondition: String, Sendable, Codable, CaseIterable {
    case clear
    case partlyCloudy
    case cloudy
    case rain
    case heavyRain
    case snow
    case sleet
    case thunder
    case windy
    case fog
    case unknown

    public var label: Bilingual {
        switch self {
        case .clear:        return Bilingual(fr: "ensoleillé",            en: "clear")
        case .partlyCloudy: return Bilingual(fr: "partiellement nuageux", en: "partly cloudy")
        case .cloudy:       return Bilingual(fr: "nuageux",               en: "cloudy")
        case .rain:         return Bilingual(fr: "pluvieux",              en: "rainy")
        case .heavyRain:    return Bilingual(fr: "fortes pluies",         en: "heavy rain")
        case .snow:         return Bilingual(fr: "neigeux",               en: "snowy")
        case .sleet:        return Bilingual(fr: "neige fondue",          en: "sleet")
        case .thunder:      return Bilingual(fr: "orageux",               en: "thunderstorms")
        case .windy:        return Bilingual(fr: "venteux",               en: "windy")
        case .fog:          return Bilingual(fr: "brumeux",               en: "foggy")
        case .unknown:      return Bilingual(fr: "indéterminé",           en: "unknown")
        }
    }

    public var sfSymbol: String {
        switch self {
        case .clear: return "sun.max.fill"
        case .partlyCloudy: return "cloud.sun.fill"
        case .cloudy: return "cloud.fill"
        case .rain: return "cloud.rain.fill"
        case .heavyRain: return "cloud.heavyrain.fill"
        case .snow: return "snowflake"
        case .sleet: return "cloud.sleet.fill"
        case .thunder: return "cloud.bolt.rain.fill"
        case .windy: return "wind"
        case .fog: return "cloud.fog.fill"
        case .unknown: return "questionmark.circle"
        }
    }
}

public struct WeatherSnapshot: Sendable, Equatable {
    public let timestamp: Date
    public let temperature: Measurement<UnitTemperature>
    public let feelsLike: Measurement<UnitTemperature>?
    public let minTemperature: Measurement<UnitTemperature>?
    public let maxTemperature: Measurement<UnitTemperature>?
    public let condition: WeatherCondition
    public let humidity: Double?
    public let windSpeed: Measurement<UnitSpeed>?
    public let locationName: String?

    public init(
        timestamp: Date,
        temperature: Measurement<UnitTemperature>,
        feelsLike: Measurement<UnitTemperature>? = nil,
        minTemperature: Measurement<UnitTemperature>? = nil,
        maxTemperature: Measurement<UnitTemperature>? = nil,
        condition: WeatherCondition,
        humidity: Double? = nil,
        windSpeed: Measurement<UnitSpeed>? = nil,
        locationName: String? = nil
    ) {
        self.timestamp = timestamp
        self.temperature = temperature
        self.feelsLike = feelsLike
        self.minTemperature = minTemperature
        self.maxTemperature = maxTemperature
        self.condition = condition
        self.humidity = humidity
        self.windSpeed = windSpeed
        self.locationName = locationName
    }
}

// MARK: - Calendar event

public struct CalendarEvent: Sendable, Identifiable, Equatable, Codable {
    public let id: String
    public let title: String
    public let startDate: Date
    public let endDate: Date
    public let location: String?
    public let isAllDay: Bool
    public let calendarTitle: String?

    public init(
        id: String,
        title: String,
        startDate: Date,
        endDate: Date,
        location: String? = nil,
        isAllDay: Bool = false,
        calendarTitle: String? = nil
    ) {
        self.id = id
        self.title = title
        self.startDate = startDate
        self.endDate = endDate
        self.location = location
        self.isAllDay = isAllDay
        self.calendarTitle = calendarTitle
    }
}

// MARK: - Homework

public struct HomeworkItem: Sendable, Identifiable, Equatable {
    public let id: String
    public let subject: String
    public let title: String
    public let details: String?
    public let dueDate: Date
    public let done: Bool

    public init(
        id: String,
        subject: String,
        title: String,
        details: String? = nil,
        dueDate: Date,
        done: Bool = false
    ) {
        self.id = id
        self.subject = subject
        self.title = title
        self.details = details
        self.dueDate = dueDate
        self.done = done
    }
}
