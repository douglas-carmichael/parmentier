import Foundation

/// A single item parsed out of an RSS/Atom feed.
public struct RSSItem: Sendable, Identifiable, Equatable, Codable {
    public var id: String
    public var title: String
    public var link: URL?
    public var summary: String?
    public var publishedAt: Date?

    public init(
        id: String = UUID().uuidString,
        title: String,
        link: URL? = nil,
        summary: String? = nil,
        publishedAt: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.link = link
        self.summary = summary
        self.publishedAt = publishedAt
    }
}

/// A feed snapshot — the channel title plus its most recent items, in
/// newest-first order.
public struct RSSFeed: Sendable, Equatable {
    public var title: String
    public var link: URL?
    public var items: [RSSItem]
    public var fetchedAt: Date

    public init(title: String, link: URL? = nil, items: [RSSItem], fetchedAt: Date = Date()) {
        self.title = title
        self.link = link
        self.items = items
        self.fetchedAt = fetchedAt
    }
}
