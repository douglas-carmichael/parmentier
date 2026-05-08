#if canImport(EventKit) && !os(tvOS)
import Foundation
import EventKit
import CCCore

/// `CalendarProviding` implementation using EventKit (system Calendar database).
public final class EventKitCalendarProvider: CalendarProviding, @unchecked Sendable {
    private let store: EKEventStore

    public init(store: EKEventStore = EKEventStore()) {
        self.store = store
    }

    public func requestAccess() async throws -> Bool {
        if #available(macOS 14.0, *) {
            do {
                let granted = try await store.requestFullAccessToEvents()
                return granted
            } catch {
                throw ProviderError.notAuthorized
            }
        } else {
            return await withCheckedContinuation { (cont: CheckedContinuation<Bool, Never>) in
                store.requestAccess(to: .event) { granted, _ in cont.resume(returning: granted) }
            }
        }
    }

    public func events(from: Date, until: Date) async throws -> [CalendarEvent] {
        let status = EKEventStore.authorizationStatus(for: .event)
        let needsRequest: Bool = {
            if #available(macOS 14.0, *) {
                return status != .fullAccess && status != .authorized
            } else {
                return status != .authorized
            }
        }()
        if needsRequest {
            let ok = try await requestAccess()
            guard ok else { throw ProviderError.notAuthorized }
        }

        let calendars = store.calendars(for: .event)
        let predicate = store.predicateForEvents(withStart: from, end: until, calendars: calendars)
        let events = store.events(matching: predicate)

        return events
            .sorted(by: { $0.startDate < $1.startDate })
            .map { ek in
                CalendarEvent(
                    id: ek.eventIdentifier ?? UUID().uuidString,
                    title: ek.title ?? "",
                    startDate: ek.startDate,
                    endDate: ek.endDate,
                    location: ek.location,
                    isAllDay: ek.isAllDay,
                    calendarTitle: ek.calendar.title
                )
            }
    }
}

#endif
