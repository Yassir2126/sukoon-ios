import DeviceActivity
import ManagedSettings
import Foundation

/// Runs in the background, watched over by the system.
/// When the user's daily listening allowance is used up, the shields go back on
/// automatically — even if the main app isn't running.
final class SukoonMonitorExtension: DeviceActivityMonitor {

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        // A new day begins: if no session is active, make sure music apps are blocked.
        if !SharedStore.isSessionActive {
            SharedStore.applyShields()
        }
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        // Day is over — re-apply the block for tomorrow.
        SharedStore.applyShields()
    }

    override func eventDidReachThreshold(_ event: DeviceActivityEvent.Name, activity: DeviceActivityName) {
        super.eventDidReachThreshold(event, activity: activity)

        // 5-minute checkpoints of real listening time feed the "time left" countdown.
        if event.rawValue.hasPrefix("used-"), let minutes = Int(event.rawValue.dropFirst(5)) {
            SharedStore.setMinutesUsedToday(SharedStore.sessionBaseUsedMinutes + minutes)
            return
        }

        guard event == .listeningLimitReached else { return }
        // Daily allowance used up: block again and remember it for today.
        SharedStore.setMinutesUsedToday(SharedStore.allowanceToday)
        SharedStore.limitHitDate = Date()
        SharedStore.applyShields()
    }
}
