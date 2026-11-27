import SwiftUI

/// From timetable: not in the first week, months after a dismissal, never after rating.
/// Per device in `UserDefaults`.
enum RatingPrompt {
    /// Seconds since 1970 from which the prompt shows; 0 = not set yet (first launch).
    static let dueDateKey = "ratingPromptDueDate"

    static func isDue(_ dueDate: Double) -> Bool {
        dueDate > 0 && Date.now.timeIntervalSince1970 >= dueDate
    }

    static func scheduleFirstPrompt(_ dueDate: inout Double) {
        if dueDate == 0 {
            dueDate = Date.now.addingTimeInterval(7 * 86400).timeIntervalSince1970
        }
    }

    static func dismissed(_ dueDate: inout Double) {
        dueDate = Date.now.addingTimeInterval(120 * 86400).timeIntervalSince1970
    }

    static func rated(_ dueDate: inout Double) {
        dueDate = .greatestFiniteMagnitude
    }
}
