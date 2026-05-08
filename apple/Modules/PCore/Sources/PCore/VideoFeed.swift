import Foundation

/// A live video feed surfaced in the dashboard. Implementations read these
/// from configuration (e.g. AppSettings) or from a remote control plane.
public struct VideoFeed: Sendable, Hashable, Identifiable, Codable {
    public enum Category: String, Sendable, Codable {
        case camera        // Security / kitchen / classroom camera
        case news          // Live news channel or ticker
        case school        // School-wide live channel (assemblies, ceremonies)
        case ambient       // Looped ambient / decorative content
    }

    public let id: String
    public let label: String
    public let streamURL: URL
    public let category: Category
    /// True when the feed already includes meaningful audio that should remain
    /// silent unless the user opts in. Cameras default to muted; a school live
    /// channel may want audio on.
    public let prefersMuted: Bool

    public init(
        id: String,
        label: String,
        streamURL: URL,
        category: Category,
        prefersMuted: Bool = true
    ) {
        self.id = id
        self.label = label
        self.streamURL = streamURL
        self.category = category
        self.prefersMuted = prefersMuted
    }
}
