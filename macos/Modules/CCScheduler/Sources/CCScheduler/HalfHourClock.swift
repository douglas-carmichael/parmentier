import Foundation
import CCCore

/// Fires a callback at every half-hour boundary (00 or 30 of any hour).
/// Lifetime is bound to the instance — release to stop firing.
@MainActor
public final class HalfHourClock {
    public typealias Tick = (TimeSlot, Date) -> Void

    private var timer: Timer?
    private let calendar: Calendar
    private let onTick: Tick

    public init(calendar: Calendar = .current, onTick: @escaping Tick) {
        self.calendar = calendar
        self.onTick = onTick
    }

    public func start() {
        scheduleNextTick()
    }

    public func stop() {
        timer?.invalidate()
        timer = nil
    }

    private func scheduleNextTick() {
        let now = Date()
        let next = nextHalfHourBoundary(after: now)
        let interval = next.timeIntervalSince(now)
        timer = Timer.scheduledTimer(withTimeInterval: max(interval, 0.5), repeats: false) { [weak self] _ in
            Task { @MainActor in self?.fire(at: next) }
        }
    }

    private func fire(at boundary: Date) {
        if let slot = TimeSlot(date: boundary, calendar: calendar) {
            onTick(slot, boundary)
        }
        scheduleNextTick()
    }

    private func nextHalfHourBoundary(after date: Date) -> Date {
        var comps = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let minute = comps.minute ?? 0
        if minute < 30 {
            comps.minute = 30
        } else {
            comps.minute = 0
            comps.hour = (comps.hour ?? 0) + 1
        }
        comps.second = 0
        return calendar.date(from: comps) ?? date.addingTimeInterval(60)
    }
}
