import SwiftUI
import CCCore

public struct HomeworkTile: View {
    public let items: [HomeworkItem]
    public let language: AppLanguage
    @Environment(\.palette) private var palette

    public init(items: [HomeworkItem], language: AppLanguage) {
        self.items = items
        self.language = language
    }

    public var body: some View {
        Tile(title: UIStrings.homework(language), icon: "book.closed.fill") {
            if items.isEmpty {
                Text(UIStrings.nothing(language))
                    .foregroundStyle(palette.secondary)
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(items.prefix(5)) { item in
                        HomeworkRow(item: item, language: language)
                    }
                }
            }
        }
    }
}

private struct HomeworkRow: View {
    let item: HomeworkItem
    let language: AppLanguage
    @Environment(\.palette) private var palette

    #if os(tvOS)
    private let checkSize: CGFloat = 28
    private let subjectSize: CGFloat = 22
    private let titleSize: CGFloat = 28
    private let dueSize: CGFloat = 22
    #else
    private let checkSize: CGFloat = 16
    private let subjectSize: CGFloat = 12
    private let titleSize: CGFloat = 15
    private let dueSize: CGFloat = 12
    #endif

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: item.done ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(item.done ? palette.accent : palette.secondary)
                .font(.system(size: checkSize))
            VStack(alignment: .leading, spacing: 2) {
                Text(item.subject)
                    .font(.system(size: subjectSize, weight: .semibold))
                    .foregroundStyle(palette.accent)
                    .textCase(.uppercase)
                Text(item.title)
                    .font(.system(size: titleSize, weight: .medium))
                Text(dueText)
                    .font(.system(size: dueSize))
                    .foregroundStyle(palette.secondary)
            }
            Spacer()
        }
    }

    private var dueText: String {
        let cal = Calendar.current
        if cal.isDateInToday(item.dueDate) { return UIStrings.dueToday(language) }
        if cal.isDateInTomorrow(item.dueDate) { return UIStrings.dueTomorrow(language) }
        let f = DateFormatter()
        f.locale = language.locale
        f.dateStyle = .medium
        return UIStrings.dueOn(f.string(from: item.dueDate), language)
    }
}
