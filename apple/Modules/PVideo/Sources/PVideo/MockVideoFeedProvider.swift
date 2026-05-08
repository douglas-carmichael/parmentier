import Foundation
import PCore

/// Stub provider returning Apple's public HLS reference streams. Lets the tile
/// wire-up be exercised on macOS and tvOS without configuring real cameras.
/// Replace with a configured/remote provider once the admin console exists.
public struct MockVideoFeedProvider: VideoFeedProviding {
    public init() {}

    public func feeds() async throws -> [VideoFeed] {
        return [
            VideoFeed(
                id: "apple-bipbop-advanced",
                label: "BipBop (Advanced)",
                streamURL: URL(string: "https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_ts/master.m3u8")!,
                category: .ambient,
                prefersMuted: true
            )
        ]
    }
}
