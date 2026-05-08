import SwiftUI
import CCCore

public struct ClockTile: View {
    public let date: Date
    public let language: AppLanguage
    public let showSeconds: Bool
    @Environment(\.palette) private var palette

    public init(date: Date, language: AppLanguage, showSeconds: Bool = false) {
        self.date = date
        self.language = language
        self.showSeconds = showSeconds
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(timeString)
                .font(.system(size: timeFontSize, weight: .thin, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(palette.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.4)
            Text(dateString.capitalized)
                .font(.system(size: dateFontSize, weight: .medium, design: .rounded))
                .foregroundStyle(palette.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    #if os(tvOS)
    private var timeFontSize: CGFloat { 180 }
    private var dateFontSize: CGFloat { 38 }
    #else
    private var timeFontSize: CGFloat { 140 }
    private var dateFontSize: CGFloat { 22 }
    #endif

    private var timeString: String {
        let f = DateFormatter()
        f.locale = language.locale
        if showSeconds {
            f.dateFormat = language == .french ? "HH:mm:ss" : "h:mm:ss a"
        } else {
            f.dateFormat = language == .french ? "HH:mm" : "h:mm a"
        }
        return f.string(from: date)
    }

    private var dateString: String {
        let f = DateFormatter()
        f.locale = language.locale
        f.dateFormat = language == .french ? "EEEE d MMMM y" : "EEEE, MMMM d, y"
        return f.string(from: date)
    }
}
