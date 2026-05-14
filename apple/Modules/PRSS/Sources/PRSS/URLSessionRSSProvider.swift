import Foundation
import PCore

/// `RSSProviding` implementation that fetches over HTTPS and parses RSS 2.0
/// with `XMLParser`. Atom feeds are recognised at a basic level (entries with
/// `<title>`, `<link href="…">`, `<summary>`, `<updated>`).
public final class URLSessionRSSProvider: RSSProviding, @unchecked Sendable {
    private let url: URL
    private let session: URLSession
    private let maxItems: Int

    public init(url: URL, maxItems: Int = 8, session: URLSession = .shared) {
        self.url = url
        self.maxItems = maxItems
        self.session = session
    }

    public func fetchFeed() async throws -> RSSFeed {
        var request = URLRequest(url: url)
        request.setValue("Parmentier RSS Reader", forHTTPHeaderField: "User-Agent")
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.timeoutInterval = 15

        let (data, response) = try await session.data(for: request)
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw ProviderError.network("HTTP \(http.statusCode)")
        }

        let parser = RSSXMLParser()
        let feed = try parser.parse(data: data)
        let trimmed = RSSFeed(
            title: feed.title,
            link: feed.link,
            items: Array(feed.items.prefix(maxItems)),
            fetchedAt: Date()
        )
        return trimmed
    }
}

// MARK: - Parser

private final class RSSXMLParser: NSObject, XMLParserDelegate {
    private enum Element: String {
        case rss, channel, item              // RSS 2.0
        case feed, entry                     // Atom
        case title, link, description, pubDate
        case summary, content, updated, published
    }

    // Channel-level
    private var channelTitle = ""
    private var channelLink: URL?

    // Item-level (current)
    private var currentTitle = ""
    private var currentLink: URL?
    private var currentSummary = ""
    private var currentDate: Date?
    private var currentGUID = ""

    private var items: [RSSItem] = []

    // Parser state
    private var elementStack: [String] = []
    private var buffer = ""
    private var inItem = false
    private var isAtom = false

    private static let rfc822: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "EEE, dd MMM yyyy HH:mm:ss Z"
        return f
    }()

    private static let iso8601: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()

    func parse(data: Data) throws -> RSSFeed {
        let parser = XMLParser(data: data)
        parser.delegate = self
        guard parser.parse() else {
            let err = parser.parserError?.localizedDescription ?? "unknown XML error"
            throw ProviderError.decoding(err)
        }
        return RSSFeed(title: channelTitle, link: channelLink, items: items)
    }

    func parser(_ parser: XMLParser,
                didStartElement elementName: String,
                namespaceURI: String?,
                qualifiedName qName: String?,
                attributes attributeDict: [String: String] = [:]) {
        let name = elementName.lowercased()
        elementStack.append(name)
        buffer = ""

        if name == "feed" { isAtom = true }
        if name == "item" || (isAtom && name == "entry") {
            inItem = true
            currentTitle = ""
            currentLink = nil
            currentSummary = ""
            currentDate = nil
            currentGUID = ""
            return
        }
        // Atom <link href="…"/> in either channel or item context
        if isAtom, name == "link", let href = attributeDict["href"], let url = URL(string: href) {
            if inItem {
                if currentLink == nil { currentLink = url }
            } else if channelLink == nil {
                channelLink = url
            }
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        buffer += string
    }

    func parser(_ parser: XMLParser, foundCDATA CDATABlock: Data) {
        if let s = String(data: CDATABlock, encoding: .utf8) {
            buffer += s
        }
    }

    func parser(_ parser: XMLParser,
                didEndElement elementName: String,
                namespaceURI: String?,
                qualifiedName qName: String?) {
        let name = elementName.lowercased()
        defer {
            if elementStack.last == name { elementStack.removeLast() }
            buffer = ""
        }
        let value = buffer.trimmingCharacters(in: .whitespacesAndNewlines)

        if name == "item" || (isAtom && name == "entry") {
            guard !currentTitle.isEmpty else { inItem = false; return }
            let id = currentGUID.isEmpty ? (currentLink?.absoluteString ?? currentTitle) : currentGUID
            items.append(RSSItem(
                id: id,
                title: currentTitle,
                link: currentLink,
                summary: currentSummary.isEmpty ? nil : currentSummary,
                publishedAt: currentDate
            ))
            inItem = false
            return
        }

        if inItem {
            switch name {
            case "title":
                currentTitle = value
            case "link":
                // RSS 2.0 puts the URL in element text; Atom uses an attribute (handled above).
                if !isAtom, let url = URL(string: value) {
                    currentLink = url
                }
            case "description", "summary", "content":
                if currentSummary.isEmpty { currentSummary = value }
            case "pubdate", "published", "updated":
                if currentDate == nil { currentDate = Self.parseDate(value) }
            case "guid", "id":
                currentGUID = value
            default: break
            }
        } else {
            // Channel/feed-level
            switch name {
            case "title":
                if channelTitle.isEmpty { channelTitle = value }
            case "link":
                if !isAtom, channelLink == nil, let url = URL(string: value) {
                    channelLink = url
                }
            default: break
            }
        }
    }

    private static func parseDate(_ s: String) -> Date? {
        if let d = rfc822.date(from: s) { return d }
        if let d = iso8601.date(from: s) { return d }
        return nil
    }
}
