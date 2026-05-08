import Foundation
import Network
import PCore

// MARK: - Local Network Calendar Relay

private let bonjourType = "_parmentier._tcp"

/// Advertises calendar events on the local network for tvOS to discover and fetch.
#if os(macOS)
public final class CalendarRelayServer: @unchecked Sendable {
    private var listener: NWListener?
    private let queue = DispatchQueue(label: "parmentier.calendar.server")
    private var payload = Data()

    public init() {}

    public func start() {
        guard let listener = try? NWListener(using: .tcp) else { return }
        listener.service = NWListener.Service(name: "Parmentier", type: bonjourType)
        listener.stateUpdateHandler = { _ in }
        listener.newConnectionHandler = { [weak self] conn in
            guard let self else { conn.cancel(); return }
            conn.start(queue: self.queue)
            let data = self.payload
            conn.send(content: data, isComplete: true, completion: .contentProcessed { _ in
                conn.cancel()
            })
        }
        listener.start(queue: queue)
        self.listener = listener
    }

    public func stop() { listener?.cancel(); listener = nil }

    public func publish(_ events: [CalendarEvent]) {
        payload = (try? JSONEncoder().encode(events)) ?? Data()
    }
}
#endif

/// Discovers a Mac on the local network and fetches calendar events from it.
public final class LocalNetworkCalendarReader: CalendarProviding, @unchecked Sendable {
    private var browser: NWBrowser?
    private var endpoint: NWEndpoint?
    private let queue = DispatchQueue(label: "parmentier.calendar.client")

    public init() { startBrowsing() }

    public func requestAccess() async throws -> Bool { true }

    public func events(from: Date, until: Date) async throws -> [CalendarEvent] {
        guard let endpoint else { return [] }
        let data = try await fetchData(from: endpoint)
        guard !data.isEmpty else { return [] }
        let all = (try? JSONDecoder().decode([CalendarEvent].self, from: data)) ?? []
        return all
            .filter { $0.startDate <= until && $0.endDate >= from }
            .sorted { $0.startDate < $1.startDate }
    }

    private func startBrowsing() {
        let browser = NWBrowser(for: .bonjour(type: bonjourType, domain: nil), using: .tcp)
        browser.browseResultsChangedHandler = { [weak self] results, _ in
            self?.endpoint = results.first?.endpoint
        }
        browser.stateUpdateHandler = { _ in }
        browser.start(queue: queue)
        self.browser = browser
    }

    private final class OnceGuard: @unchecked Sendable {
        var resumed = false
    }

    private func fetchData(from endpoint: NWEndpoint) async throws -> Data {
        try await withCheckedThrowingContinuation { cont in
            let conn = NWConnection(to: endpoint, using: .tcp)
            let once = OnceGuard()
            conn.stateUpdateHandler = { state in
                switch state {
                case .ready:
                    conn.receiveMessage { data, _, _, error in
                        guard !once.resumed else { return }
                        once.resumed = true
                        if let error { cont.resume(throwing: error) }
                        else { cont.resume(returning: data ?? Data()) }
                        conn.cancel()
                    }
                case .failed(let error):
                    guard !once.resumed else { return }
                    once.resumed = true
                    cont.resume(throwing: error)
                case .cancelled:
                    guard !once.resumed else { return }
                    once.resumed = true
                    cont.resume(returning: Data())
                default: break
                }
            }
            conn.start(queue: self.queue)
        }
    }
}

// MARK: - Mock

public struct MockCalendarProvider: CalendarProviding {
    private let language: AppLanguage

    public init(language: AppLanguage = .french) {
        self.language = language
    }

    public func requestAccess() async throws -> Bool { true }

    public func events(from: Date, until: Date) async throws -> [CalendarEvent] {
        let cal = Calendar.current
        let inOneHour = cal.date(byAdding: .hour, value: 1, to: from) ?? from
        let inTwoHours = cal.date(byAdding: .hour, value: 2, to: from) ?? from
        let tomorrow = cal.date(byAdding: .day, value: 1, to: from) ?? from
        return [
            CalendarEvent(id: "mock-1",
                          title: Bilingual(fr: "Réunion", en: "Meeting")(language),
                          startDate: inOneHour,
                          endDate: cal.date(byAdding: .minute, value: 30, to: inOneHour) ?? inOneHour,
                          location: Bilingual(fr: "Bureau", en: "Office")(language),
                          calendarTitle: Bilingual(fr: "Travail", en: "Work")(language)),
            CalendarEvent(id: "mock-2",
                          title: "Sport",
                          startDate: inTwoHours,
                          endDate: cal.date(byAdding: .hour, value: 1, to: inTwoHours) ?? inTwoHours,
                          calendarTitle: Bilingual(fr: "Personnel", en: "Personal")(language)),
            CalendarEvent(id: "mock-3",
                          title: Bilingual(fr: "Cours de musique", en: "Music lesson")(language),
                          startDate: tomorrow,
                          endDate: cal.date(byAdding: .hour, value: 1, to: tomorrow) ?? tomorrow,
                          calendarTitle: Bilingual(fr: "Personnel", en: "Personal")(language))
        ].filter { $0.startDate <= until }
    }
}
