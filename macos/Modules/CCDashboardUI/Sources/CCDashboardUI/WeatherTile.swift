import SwiftUI
import CCCore

public struct WeatherTile: View {
    public let snapshot: WeatherSnapshot?
    public let tomorrow: WeatherSnapshot?
    public let language: AppLanguage
    @Environment(\.palette) private var palette

    public init(snapshot: WeatherSnapshot?, tomorrow: WeatherSnapshot?, language: AppLanguage) {
        self.snapshot = snapshot
        self.tomorrow = tomorrow
        self.language = language
    }

    public var body: some View {
        Tile(title: UIStrings.weather(language), icon: "cloud.sun.fill") {
            if let s = snapshot {
                content(s)
            } else {
                Text(UIStrings.loading(language))
                    .foregroundStyle(palette.secondary)
            }
        }
    }

    #if os(tvOS)
    private let iconSize: CGFloat = 100
    private let tempSize: CGFloat = 120
    private let conditionSize: CGFloat = 32
    private let minMaxSize: CGFloat = 26
    private let tomorrowSize: CGFloat = 24
    #else
    private let iconSize: CGFloat = 64
    private let tempSize: CGFloat = 80
    private let conditionSize: CGFloat = 18
    private let minMaxSize: CGFloat = 14
    private let tomorrowSize: CGFloat = 13
    #endif

    @ViewBuilder
    private func content(_ s: WeatherSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline, spacing: 16) {
                Image(systemName: s.condition.sfSymbol)
                    .font(.system(size: iconSize))
                    .foregroundStyle(palette.accent)
                Text("\(Int(s.temperature.value.rounded()))°")
                    .font(.system(size: tempSize, weight: .thin, design: .rounded))
                    .monospacedDigit()
            }
            Text(s.condition.label(language).capitalized)
                .font(.system(size: conditionSize, weight: .medium))
                .foregroundStyle(palette.secondary)
            if let mn = s.minTemperature, let mx = s.maxTemperature {
                HStack(spacing: 14) {
                    Label("\(Int(mn.value.rounded()))°", systemImage: "arrow.down")
                    Label("\(Int(mx.value.rounded()))°", systemImage: "arrow.up")
                }
                .font(.system(size: minMaxSize, weight: .semibold))
                .foregroundStyle(palette.secondary)
            }
            if let t = tomorrow {
                Divider().background(palette.secondary.opacity(0.3))
                HStack(spacing: 10) {
                    Image(systemName: t.condition.sfSymbol)
                        .font(.system(size: tomorrowSize))
                        .foregroundStyle(palette.accent)
                    Text("\(UIStrings.tomorrow(language)) — \(t.condition.label(language)). \(Int((t.minTemperature?.value ?? t.temperature.value).rounded()))° / \(Int((t.maxTemperature?.value ?? t.temperature.value).rounded()))°")
                        .font(.system(size: tomorrowSize))
                        .foregroundStyle(palette.secondary)
                }
            }
        }
    }
}
