import Foundation
import ActivityKit

/// Starts and ends the lock-screen / Dynamic Island session countdown.
@MainActor
enum LiveActivityManager {
    static func startSession(allowedMinutes: Int) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        endAll()

        let now = Date()
        let end = now.addingTimeInterval(TimeInterval(allowedMinutes * 60))
        let attributes = SessionActivityAttributes(allowedMinutes: allowedMinutes)
        let state = SessionActivityAttributes.ContentState(startDate: now, endDate: end)

        _ = try? Activity.request(
            attributes: attributes,
            content: .init(state: state, staleDate: end)
        )
    }

    static func endAll() {
        Task {
            for activity in Activity<SessionActivityAttributes>.activities {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
        }
    }
}
