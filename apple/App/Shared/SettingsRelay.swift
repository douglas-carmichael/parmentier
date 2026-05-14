import Foundation
import Network
import PCore

struct SyncedSettings: Codable, Equatable {
    var tileOrder: [TileKind]
    var language: AppLanguage
    var showSeconds: Bool
    var videoFeeds: [VideoFeed] = []
    var rssFeedURL: String = ""

    enum CodingKeys: String, CodingKey {
        case tileOrder, language, showSeconds, videoFeeds, rssFeedURL
    }

    init(tileOrder: [TileKind], language: AppLanguage, showSeconds: Bool, videoFeeds: [VideoFeed] = [], rssFeedURL: String = "") {
        self.tileOrder = tileOrder
        self.language = language
        self.showSeconds = showSeconds
        self.videoFeeds = videoFeeds
        self.rssFeedURL = rssFeedURL
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        tileOrder = try c.decode([TileKind].self, forKey: .tileOrder)
        language = try c.decode(AppLanguage.self, forKey: .language)
        showSeconds = try c.decode(Bool.self, forKey: .showSeconds)
        videoFeeds = try c.decodeIfPresent([VideoFeed].self, forKey: .videoFeeds) ?? []
        rssFeedURL = try c.decodeIfPresent(String.self, forKey: .rssFeedURL) ?? ""
    }
}

private let bonjourType = "_parmentier-cfg._tcp"

#if os(macOS)
final class SettingsRelayServer: @unchecked Sendable {
    private var listener: NWListener?
    private let queue = DispatchQueue(label: "parmentier.settings.server")
    private var connections: [NWConnection] = []
    private var currentPayload = Data()
    var onSettingsReceived: @Sendable (SyncedSettings) -> Void = { _ in }

    func start() {
        guard let listener = try? NWListener(using: .tcp) else { return }
        listener.service = NWListener.Service(name: "ParmentierSettings", type: bonjourType)
        listener.stateUpdateHandler = { _ in }
        listener.newConnectionHandler = { [weak self] conn in
            self?.handleNewConnection(conn)
        }
        listener.start(queue: queue)
        self.listener = listener
    }

    func stop() {
        connections.forEach { $0.cancel() }
        connections.removeAll()
        listener?.cancel()
        listener = nil
    }

    func publish(_ synced: SyncedSettings) {
        currentPayload = (try? JSONEncoder().encode(synced)) ?? Data()
        broadcastToAll()
    }

    private func handleNewConnection(_ conn: NWConnection) {
        conn.start(queue: queue)
        connections.append(conn)
        sendPayload(to: conn)
        startReading(conn)
        conn.stateUpdateHandler = { [weak self] state in
            switch state {
            case .failed, .cancelled:
                self?.removeConnection(conn)
            default: break
            }
        }
    }

    private func startReading(_ conn: NWConnection) {
        conn.receive(minimumIncompleteLength: 4, maximumLength: 4) { [weak self] data, _, _, error in
            guard let self, let data, data.count == 4, error == nil else { return }
            let length = Int(data.withUnsafeBytes { $0.load(as: UInt32.self).bigEndian })
            guard length > 0, length < 65536 else { return }
            conn.receive(minimumIncompleteLength: length, maximumLength: length) { [weak self] data, _, _, error in
                guard let self, let data, error == nil else { return }
                if let synced = try? JSONDecoder().decode(SyncedSettings.self, from: data) {
                    self.onSettingsReceived(synced)
                }
                self.startReading(conn)
            }
        }
    }

    private func broadcastToAll() {
        for conn in connections {
            sendPayload(to: conn)
        }
    }

    private func sendPayload(to conn: NWConnection) {
        let payload = currentPayload
        var length = UInt32(payload.count).bigEndian
        var frame = Data(bytes: &length, count: 4)
        frame.append(payload)
        conn.send(content: frame, completion: .contentProcessed { _ in })
    }

    private func removeConnection(_ conn: NWConnection) {
        connections.removeAll { $0 === conn }
    }
}
#endif

final class SettingsRelayClient: @unchecked Sendable {
    private var browser: NWBrowser?
    private var connection: NWConnection?
    private var lastEndpoint: NWEndpoint?
    private let queue = DispatchQueue(label: "parmentier.settings.client")
    var onSettingsReceived: @Sendable (SyncedSettings) -> Void = { _ in }

    func start() {
        let browser = NWBrowser(for: .bonjour(type: bonjourType, domain: nil), using: .tcp)
        browser.browseResultsChangedHandler = { [weak self] results, _ in
            if let endpoint = results.first?.endpoint {
                self?.connectTo(endpoint)
            }
        }
        browser.start(queue: queue)
        self.browser = browser
    }

    func stop() {
        browser?.cancel()
        connection?.cancel()
    }

    func publish(_ synced: SyncedSettings) {
        guard let conn = connection, let data = try? JSONEncoder().encode(synced) else { return }
        var length = UInt32(data.count).bigEndian
        var frame = Data(bytes: &length, count: 4)
        frame.append(data)
        conn.send(content: frame, completion: .contentProcessed { _ in })
    }

    private func connectTo(_ endpoint: NWEndpoint) {
        if let last = lastEndpoint, last == endpoint, connection != nil { return }
        connection?.cancel()
        lastEndpoint = endpoint
        let conn = NWConnection(to: endpoint, using: .tcp)
        conn.stateUpdateHandler = { [weak self] state in
            switch state {
            case .ready:
                self?.startReading(conn)
            case .failed:
                self?.connection = nil
                self?.queue.asyncAfter(deadline: .now() + 2) { [weak self] in
                    self?.connectTo(endpoint)
                }
            default: break
            }
        }
        conn.start(queue: queue)
        self.connection = conn
    }

    private func startReading(_ conn: NWConnection) {
        conn.receive(minimumIncompleteLength: 4, maximumLength: 4) { [weak self] data, _, _, error in
            guard let self, let data, data.count == 4, error == nil else { return }
            let length = Int(data.withUnsafeBytes { $0.load(as: UInt32.self).bigEndian })
            guard length > 0, length < 65536 else { return }
            conn.receive(minimumIncompleteLength: length, maximumLength: length) { [weak self] data, _, _, error in
                guard let self, let data, error == nil else { return }
                if let synced = try? JSONDecoder().decode(SyncedSettings.self, from: data) {
                    self.onSettingsReceived(synced)
                }
                self.startReading(conn)
            }
        }
    }
}
