import Foundation
import CoreLocation
import WeatherKit
import CCCore

/// `WeatherProviding` implementation backed by Apple WeatherKit.
/// Requires the WeatherKit capability and Apple Developer Program membership.
public final class WeatherKitProvider: WeatherProviding, @unchecked Sendable {
    private let service = WeatherService.shared
    private let location: CLLocation
    private let locationName: String?

    public init(latitude: Double, longitude: Double, locationName: String? = nil) {
        self.location = CLLocation(latitude: latitude, longitude: longitude)
        self.locationName = locationName
    }

    public func currentWeather() async throws -> WeatherSnapshot {
        let weather = try await service.weather(for: location)
        let current = weather.currentWeather
        let today = weather.dailyForecast.first

        return WeatherSnapshot(
            timestamp: current.date,
            temperature: current.temperature.toCelsius(),
            feelsLike: current.apparentTemperature.toCelsius(),
            minTemperature: today?.lowTemperature.toCelsius(),
            maxTemperature: today?.highTemperature.toCelsius(),
            condition: WeatherKitMapping.map(current.condition),
            humidity: current.humidity,
            windSpeed: current.wind.speed.toKilometersPerHour(),
            locationName: locationName
        )
    }

    public func tomorrowForecast() async throws -> WeatherSnapshot {
        let weather = try await service.weather(for: location)
        let tomorrow = weather.dailyForecast.dropFirst().first
        guard let day = tomorrow else {
            throw ProviderError.other("No forecast for tomorrow")
        }
        return WeatherSnapshot(
            timestamp: day.date,
            temperature: day.highTemperature.toCelsius(),
            minTemperature: day.lowTemperature.toCelsius(),
            maxTemperature: day.highTemperature.toCelsius(),
            condition: WeatherKitMapping.map(day.condition),
            humidity: nil,
            windSpeed: day.wind.speed.toKilometersPerHour(),
            locationName: locationName
        )
    }
}

private extension Measurement where UnitType == UnitTemperature {
    func toCelsius() -> Measurement<UnitTemperature> {
        converted(to: .celsius)
    }
}

private extension Measurement where UnitType == UnitSpeed {
    func toKilometersPerHour() -> Measurement<UnitSpeed> {
        converted(to: .kilometersPerHour)
    }
}

enum WeatherKitMapping {
    static func map(_ condition: WeatherKit.WeatherCondition) -> CCCore.WeatherCondition {
        switch condition {
        case .clear, .mostlyClear, .hot:
            return .clear
        case .partlyCloudy:
            return .partlyCloudy
        case .cloudy, .mostlyCloudy:
            return .cloudy
        case .drizzle, .rain, .freezingDrizzle, .freezingRain:
            return .rain
        case .heavyRain, .tropicalStorm, .hurricane:
            return .heavyRain
        case .snow, .heavySnow, .flurries, .blowingSnow, .blizzard:
            return .snow
        case .sleet, .wintryMix, .hail:
            return .sleet
        case .thunderstorms, .strongStorms, .scatteredThunderstorms, .isolatedThunderstorms:
            return .thunder
        case .windy, .breezy, .blowingDust:
            return .windy
        case .foggy, .haze, .smoky:
            return .fog
        case .frigid:
            return .clear
        default:
            return .unknown
        }
    }
}
