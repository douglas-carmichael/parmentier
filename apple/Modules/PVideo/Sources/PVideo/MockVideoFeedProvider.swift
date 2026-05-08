import Foundation
import PCore

/// Stub provider returning Apple's public HLS reference stream. Lets the tile
/// wire-up be exercised on macOS and tvOS without configuring real cameras.
public struct MockVideoFeedProvider: VideoFeedProviding {
    public init() {}

    public func feeds() async throws -> [VideoFeed] {
        return [
            VideoFeed(
                id: "apple-bipbop-advanced",
                label: "BipBop (Advanced)",
                streamURL: "https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_ts/master.m3u8",
                category: .ambient,
                prefersMuted: true
            )
        ]
    }
}

/// Returns a fixed list of feeds supplied at construction time. Used to
/// surface the user's configured HLS streams from `AppSettings`.
public struct ConfiguredVideoFeedProvider: VideoFeedProviding {
    public let configuredFeeds: [VideoFeed]

    public init(_ feeds: [VideoFeed]) {
        self.configuredFeeds = feeds
    }

    public func feeds() async throws -> [VideoFeed] {
        configuredFeeds
    }
}
