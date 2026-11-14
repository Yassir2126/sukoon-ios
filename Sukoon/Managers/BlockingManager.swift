import Foundation
import FamilyControls
import ManagedSettings
import DeviceActivity
import SwiftUI

@MainActor
final class BlockingManager: ObservableObject {
    @Published var selection = FamilyActivitySelection() {
        didSet { SharedStore.saveSelection(selection) }
    }
    @Published var isAuthorized = false
    @Published var isSessionActive = false
    /// True when Screen Time authorization was denied or unavailable
    /// (e.g. free developer account without the Family Controls entitlement).
    @Published var authorizationFailed = false

    private let center = DeviceActivityCenter()

    init() {
        if let saved = SharedStore.loadSelection() {
            selection = saved
        }
        isSessionActive = SharedStore.isSessionActive
        isAuthorized = AuthorizationCenter.shared.authorizationStatus == .approved
    }

    var hasSelection: Bool {
        !selection.applicationTokens.isEmpty || !selection.categoryTokens.isEmpty
    }

    var hasHitLimitToday: Bool { SharedStore.hasHitLimitToday }

    func requestAuthorization() async {
        #if targetEnvironment(simulator)
        // Screen Time authorization is unavailable in the Simulator; pretend it
        // succeeded so the rest of the app can be exercised. Real blocking
        // requires a physical device.
        isAuthorized = true
        #else
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            isAuthorized = true
            authorizationFailed = false
        } catch {
            isAuthorized = false
            authorizationFailed = true
        }
        #endif
    }

    /// Minutes of listening left today. In authorized mode this comes from the
    /// monitor's 5-minute checkpoints (pauses don't count); in test mode an
    /// active session counts down in wall-clock time.
    func remainingMinutes(allowance: Int, at date: Date = Date()) -> Int {
        var used = SharedStore.minutesUsedToday
        if isSessionActive, !isAuthorized, let start = SharedStore.sessionStartDate {
            used += Int(date.timeIntervalSince(start) / 60)
        }
        return max(0, allowance - used)
    }

    /// Seconds-precision variant, for the ticking-timer animation.
    func remainingSeconds(allowance: Int, at date: Date = Date()) -> Int {
        var usedSeconds = SharedStore.minutesUsedToday * 60
        if isSessionActive, !isAuthorized, let start = SharedStore.sessionStartDate {
            usedSeconds += Int(date.timeIntervalSince(start))
        }
        return max(0, allowance * 60 - usedSeconds)
    }

    /// Puts the shields up on all selected music apps.
    func block() {
        // Test mode: bank the wall-clock listening time before closing the session.
        if !isAuthorized, isSessionActive, let start = SharedStore.sessionStartDate {
            let elapsed = Int(Date().timeIntervalSince(start) / 60)
            let cap = max(SharedStore.allowanceToday, SharedStore.minutesUsedToday)
            SharedStore.setMinutesUsedToday(min(SharedStore.minutesUsedToday + elapsed, cap))
        }
        SharedStore.sessionStartDate = nil
        SharedStore.applyShields()
        isSessionActive = false
        center.stopMonitoring([.dailyLimit])
        LiveActivityManager.endAll()
    }

    /// Called after the user passes the quiz: lifts the shields and starts
    /// a usage monitor that re-blocks once the daily allowance is consumed.
    func startListeningSession(allowedMinutes: Int) {
        guard allowedMinutes > 0 else { return }

        SharedStore.removeShields()
        SharedStore.isSessionActive = true
        isSessionActive = true

        // Bookkeeping for the "time left" countdown.
        SharedStore.sessionBaseUsedMinutes = SharedStore.minutesUsedToday
        SharedStore.allowanceToday = SharedStore.minutesUsedToday + allowedMinutes
        SharedStore.sessionStartDate = Date()

        LiveActivityManager.startSession(allowedMinutes: allowedMinutes)

        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: 0, minute: 0),
            intervalEnd: DateComponents(hour: 23, minute: 59),
            repeats: true
        )

        // Checkpoint every 5 minutes of real listening, plus the final cutoff.
        var events: [DeviceActivityEvent.Name: DeviceActivityEvent] = [:]
        var checkpoint = 5
        while checkpoint < allowedMinutes {
            events[DeviceActivityEvent.Name("used-\(checkpoint)")] = makeEvent(thresholdMinutes: checkpoint)
            checkpoint += 5
        }
        events[.listeningLimitReached] = makeEvent(thresholdMinutes: allowedMinutes)

        center.stopMonitoring([.dailyLimit])
        do {
            try center.startMonitoring(.dailyLimit, during: schedule, events: events)
        } catch {
            // Monitoring only works with Screen Time authorization (paid team).
            // If we're authorized and it still failed, fail safe: keep apps blocked.
            // Without authorization (test mode), keep the session so the rest of
            // the flow — including the Live Activity — can be exercised.
            if isAuthorized {
                SharedStore.applyShields()
                SharedStore.isSessionActive = false
                isSessionActive = false
                LiveActivityManager.endAll()
            }
        }
    }

    private func makeEvent(thresholdMinutes: Int) -> DeviceActivityEvent {
        DeviceActivityEvent(
            applications: selection.applicationTokens,
            categories: selection.categoryTokens,
            webDomains: [],
            threshold: DateComponents(minute: thresholdMinutes)
        )
    }

    /// "Delete account": stop monitoring, drop shields, forget the selection.
    func reset() {
        center.stopMonitoring([.dailyLimit])
        SharedStore.clearAllShields()
        selection = FamilyActivitySelection()
        isSessionActive = false
    }

    /// Refresh published state from the shared store (e.g. after the extension re-blocked).
    func refresh() {
        isSessionActive = SharedStore.isSessionActive
        if !isSessionActive {
            LiveActivityManager.endAll()
        }
        objectWillChange.send()
    }
}
