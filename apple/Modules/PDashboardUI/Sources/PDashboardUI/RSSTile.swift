import SwiftUI
import PCore

public struct RSSTile: View {
    public let feed: RSSFeed?
    public let language: AppLanguage
    @Environment(\.palette) private var palette

    public init(feed: RSSFeed?, language: AppLanguage) {
        self.feed = feed
        self.language = language
    }

    public var body: some View {
        Tile(title: title, icon: "newspaper.fill") {
            if let feed {
                content(feed)
            } else {
                Text(UIStrings.loading(language))
                    .foregroundStyle(palette.secondary)
            }
        }
    }

    private var title: String {
        if let feedTitle = feed?.title, !feedTitle.isEmpty {
            return feedTitle
        }
        return UIStrings.news(language)
    }

    #if os(tvOS)
    private let titleSize: CGFloat = 26
    private let metaSize: CGFloat = 20
    private let rowSpacing: CGFloat = 14
    private let maxRows: Int = 4
    #else
    private let titleSize: CGFloat = 14
    private let metaSize: CGFloat = 11
    private let rowSpacing: CGFloat = 8
    private let maxRows: Int = 5
    #endif

    @ViewBuilder
    private func content(_ feed: RSSFeed) -> some View {
        if feed.items.isEmpty {
            Text(UIStrings.noNews(language))
                .foregroundStyle(palette.secondary)
        } else {
            VStack(alignment: .leading, spacing: rowSpacing) {
                ForEach(feed.items.prefix(maxRows)) { item in
                    row(item)
                }
            }
        }
    }

    @ViewBuilder
    private func row(_ item: RSSItem) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(item.title)
                .font(.system(size: titleSize, weight: .medium))
                .lineLimit(2)
            if let when = item.publishedAt {
                Text(relative(when))
                    .font(.system(size: metaSize))
                    .foregroundStyle(palette.secondary)
            }
        }
    }

    private func relative(_ date: Date) -> String {
        let f = RelativeDateTimeFormatter()
        f.locale = language.locale
        f.unitsStyle = .short
        return f.localizedString(for: date, relativeTo: Date())
    }
}
