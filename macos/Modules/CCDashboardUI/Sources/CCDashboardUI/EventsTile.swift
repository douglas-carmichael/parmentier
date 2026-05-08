import SwiftUI
import CCCore

public struct EventsTile: View {
    public let events: [CalendarEvent]
    public let language: AppLanguage
    @Environment(\.palette) private var palette

    public init(events: [CalendarEvent], language: AppLanguage) {
        self.events = events
        self.language = language
    }

    public var body: some View {
        Tile(title: UIStrings.events(language), icon: "calendar") {
            if events.isEmpty {
                Text(UIStrings.nothing(language))
                    .foregroundStyle(palette.secondary)
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(events.prefix(5)) { event in
                        EventRow(event: event, language: language)
                    }
                }
            }
        }
    }
}

private struct EventRow: View {
    let event: CalendarEvent
    let language: AppLanguage
    @Environment(\.palette) private var palette

    #if os(tvOS)
    private let timeSize: CGFloat = 26
    private let daySize: CGFloat = 20
    private let timeColumnWidth: CGFloat = 110
    private let titleSize: CGFloat = 28
    private let locationSize: CGFloat = 22
    #else
    private let timeSize: CGFloat = 14
    private let daySize: CGFloat = 11
    private let timeColumnWidth: CGFloat = 64
    private let titleSize: CGFloat = 15
    private let locationSize: CGFloat = 12
    #endif

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .trailing, spacing: 2) {
                Text(timeString)
                    .font(.system(size: timeSize, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                Text(dayString)
                    .font(.system(size: daySize))
                    .foregroundStyle(palette.secondary)
            }
            .frame(width: timeColumnWidth, alignment: .trailing)
            RoundedRectangle(cornerRadius: 2)
                .fill(palette.accent)
                .frame(width: 3)
            VStack(alignment: .leading, spacing: 2) {
                Text(event.title)
                    .font(.system(size: titleSize, weight: .medium))
                if let loc = event.location, !loc.isEmpty {
                    Text(loc)
                        .font(.system(size: locationSize))
                        .foregroundStyle(palette.secondary)
                }
            }
            Spacer()
        }
    }

    private var timeString: String {
        if event.isAllDay { return language == .french ? "Journée" : "All day" }
        let f = DateFormatter()
        f.locale = language.locale
        f.timeStyle = .short
        return f.string(from: event.startDate)
    }

    private var dayString: String {
        let cal = Calendar.current
        if cal.isDateInToday(event.startDate) {
            return language == .french ? "Aujourd'hui" : "Today"
        }
        if cal.isDateInTomorrow(event.startDate) {
            return language == .french ? "Demain" : "Tomorrow"
        }
        let f = DateFormatter()
        f.locale = language.locale
        f.dateFormat = language == .french ? "EEE d MMM" : "EEE, MMM d"
        return f.string(from: event.startDate)
    }
}
