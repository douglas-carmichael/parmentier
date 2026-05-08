import Foundation
import CCCore

/// Hard-coded weather provider for previews, tests, and offline mode.
public struct MockWeatherProvider: WeatherProviding {
    public let locationName: String
    public init(locationName: String = "Lille") {
        self.locationName = locationName
    }

    public func currentWeather() async throws -> WeatherSnapshot {
        WeatherSnapshot(
            timestamp: Date(),
            temperature: .init(value: 17, unit: .celsius),
            feelsLike: .init(value: 16, unit: .celsius),
            minTemperature: .init(value: 12, unit: .celsius),
            maxTemperature: .init(value: 21, unit: .celsius),
            condition: .partlyCloudy,
            humidity: 0.65,
            windSpeed: .init(value: 12, unit: .kilometersPerHour),
            locationName: locationName
        )
    }

    public func tomorrowForecast() async throws -> WeatherSnapshot {
        WeatherSnapshot(
            timestamp: Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date(),
            temperature: .init(value: 15, unit: .celsius),
            minTemperature: .init(value: 10, unit: .celsius),
            maxTemperature: .init(value: 19, unit: .celsius),
            condition: .rain,
            humidity: 0.78,
            windSpeed: .init(value: 18, unit: .kilometersPerHour),
            locationName: locationName
        )
    }
}
