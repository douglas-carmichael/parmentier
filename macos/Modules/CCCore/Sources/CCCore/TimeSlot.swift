import Foundation

/// A half-hour announcement slot between 7h00 and 23h00 inclusive.
public struct TimeSlot: Sendable, Hashable, Comparable, CustomStringConvertible {
    public let hour: Int
    public let minute: Int   // 0 or 30

    public init?(hour: Int, minute: Int) {
        guard (7...23).contains(hour), minute == 0 || minute == 30 else { return nil }
        self.hour = hour
        self.minute = minute
    }

    public init?(date: Date, calendar: Calendar = .current) {
        let comps = calendar.dateComponents([.hour, .minute], from: date)
        guard let h = comps.hour, let m = comps.minute else { return nil }
        let snappedMinute = m == 0 ? 0 : (m == 30 ? 30 : -1)
        guard snappedMinute >= 0 else { return nil }
        self.init(hour: h, minute: snappedMinute)
    }

    public var description: String {
        String(format: "%02d:%02d", hour, minute)
    }

    /// Returns the slot identifier matching the original sound file naming
    /// (e.g. "7h", "7h30", ..., "23h").
    public var soundKey: String {
        minute == 0 ? "\(hour)h" : "\(hour)h30"
    }

    public static func < (lhs: TimeSlot, rhs: TimeSlot) -> Bool {
        if lhs.hour != rhs.hour { return lhs.hour < rhs.hour }
        return lhs.minute < rhs.minute
    }

    /// All valid slots in chronological order.
    public static let allSlots: [TimeSlot] = (7...23).flatMap { hour -> [TimeSlot] in
        if hour == 23 {
            return [TimeSlot(hour: 23, minute: 0)!]
        }
        return [TimeSlot(hour: hour, minute: 0)!, TimeSlot(hour: hour, minute: 30)!]
    }
}
