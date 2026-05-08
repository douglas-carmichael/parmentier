import Foundation

/// A live video feed surfaced in the dashboard. Implementations read these
/// from configuration (e.g. AppSettings) or from a remote control plane.
public struct VideoFeed: Sendable, Hashable, Identifiable, Codable {
    public enum Category: String, Sendable, Codable, CaseIterable {
        case camera        // Security / kitchen / classroom camera
        case news          // Live news channel or ticker
        case school        // School-wide live channel (assemblies, ceremonies)
        case ambient       // Looped ambient / decorative content
    }

    public var id: String
    public var label: String
    /// Stored as String so SwiftUI text fields can bind directly. Use `url`
    /// to obtain a parsed `URL` (returns nil for malformed entries).
    public var streamURL: String
    public var category: Category
    /// True when the feed already includes meaningful audio that should remain
    /// silent unless the user opts in. Cameras default to muted; a school live
    /// channel may want audio on.
    public var prefersMuted: Bool

    public init(
        id: String = UUID().uuidString,
        label: String,
        streamURL: String,
        category: Category = .ambient,
        prefersMuted: Bool = true
    ) {
        self.id = id
        self.label = label
        self.streamURL = streamURL
        self.category = category
        self.prefersMuted = prefersMuted
    }

    public var url: URL? { URL(string: streamURL) }
}
