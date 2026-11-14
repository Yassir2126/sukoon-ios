import Foundation
import ActivityKit

/// Live Activity model for an active listening session — shared between
/// the app (which starts it) and the widget extension (which renders it).
struct SessionActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        /// When the session started.
        var startDate: Date
        /// Start + allowance: the latest moment the apps re-lock.
        var endDate: Date
    }

    var allowedMinutes: Int
}
