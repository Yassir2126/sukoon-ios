import Foundation
import FamilyControls
import ManagedSettings
import DeviceActivity

/// Shared state between the main app and the DeviceActivity monitor extension,
/// persisted in the App Group so both processes see the same data.
enum SharedStore {
    static let appGroupID = "group.com.yassir.sukoon"

    private enum Keys {
        static let selection = "blockedSelection"
        static let progress = "userProgress"
        static let profile = "userProfile"
        static let stats = "userStats"
        static let sessionActive = "sessionActive"
        static let limitHitDate = "limitHitDate"
    }

    private static let dayKeyFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.calendar = Calendar.current
        return f
    }()

    static func dayKey(_ date: Date) -> String {
        dayKeyFormatter.string(from: date)
    }

    static var defaults: UserDefaults {
        UserDefaults(suiteName: appGroupID) ?? .standard
    }

    static let shieldStore = ManagedSettingsStore(named: ManagedSettingsStore.Name("sukoon.shield"))

    // MARK: - Blocked app selection

    static func saveSelection(_ selection: FamilyActivitySelection) {
        if let data = try? JSONEncoder().encode(selection) {
            defaults.set(data, forKey: Keys.selection)
        }
    }

    static func loadSelection() -> FamilyActivitySelection? {
        guard let data = defaults.data(forKey: Keys.selection) else { return nil }
        return try? JSONDecoder().decode(FamilyActivitySelection.self, from: data)
    }

    // MARK: - Shields

    /// Blocks the selected music apps and categories.
    static func applyShields() {
        guard let selection = loadSelection() else { return }
        shieldStore.shield.applications = selection.applicationTokens.isEmpty ? nil : selection.applicationTokens
        shieldStore.shield.applicationCategories = selection.categoryTokens.isEmpty
            ? nil
            : .specific(selection.categoryTokens)
        isSessionActive = false
    }

    /// Temporarily lifts the block (after a passed quiz).
    static func removeShields() {
        shieldStore.shield.applications = nil
        shieldStore.shield.applicationCategories = nil
    }

    static func clearAllShields() {
        shieldStore.clearAllSettings()
    }

    // MARK: - Daily usage (drives the "time left" countdown)

    private enum UsageKeys {
        static let used = "minutesUsedToday"
        static let usedDay = "minutesUsedDay"
        static let allowance = "allowanceToday"
        static let sessionStart = "sessionStartDate"
        static let sessionBase = "sessionBaseUsedMinutes"
    }

    /// Minutes of music already consumed today (resets at midnight).
    static var minutesUsedToday: Int {
        guard defaults.string(forKey: UsageKeys.usedDay) == dayKey(Date()) else { return 0 }
        return defaults.integer(forKey: UsageKeys.used)
    }

    static func setMinutesUsedToday(_ minutes: Int) {
        defaults.set(dayKey(Date()), forKey: UsageKeys.usedDay)
        defaults.set(max(minutes, 0), forKey: UsageKeys.used)
    }

    /// Today's total cap (used + granted), so the extension knows when it's all gone.
    static var allowanceToday: Int {
        get { defaults.integer(forKey: UsageKeys.allowance) }
        set { defaults.set(newValue, forKey: UsageKeys.allowance) }
    }

    /// Minutes already used when the current session began (checkpoint baseline).
    static var sessionBaseUsedMinutes: Int {
        get { defaults.integer(forKey: UsageKeys.sessionBase) }
        set { defaults.set(newValue, forKey: UsageKeys.sessionBase) }
    }

    static var sessionStartDate: Date? {
        get { defaults.object(forKey: UsageKeys.sessionStart) as? Date }
        set { defaults.set(newValue, forKey: UsageKeys.sessionStart) }
    }

    // MARK: - Session state

    static var isSessionActive: Bool {
        get { defaults.bool(forKey: Keys.sessionActive) }
        set { defaults.set(newValue, forKey: Keys.sessionActive) }
    }

    /// Set by the monitor extension when the daily allowance threshold is reached.
    static var limitHitDate: Date? {
        get { defaults.object(forKey: Keys.limitHitDate) as? Date }
        set { defaults.set(newValue, forKey: Keys.limitHitDate) }
    }

    static var hasHitLimitToday: Bool {
        guard let date = limitHitDate else { return false }
        return Calendar.current.isDateInToday(date)
    }

    // MARK: - Progress

    static func saveProgress(_ progress: UserProgress) {
        if let data = try? JSONEncoder().encode(progress) {
            defaults.set(data, forKey: Keys.progress)
        }
    }

    static func loadProgress() -> UserProgress {
        guard let data = defaults.data(forKey: Keys.progress),
              let progress = try? JSONDecoder().decode(UserProgress.self, from: data)
        else { return UserProgress() }
        return progress
    }

    // MARK: - Profile

    static func saveProfile(_ profile: UserProfile) {
        if let data = try? JSONEncoder().encode(profile) {
            defaults.set(data, forKey: Keys.profile)
        }
    }

    static func loadProfile() -> UserProfile {
        guard let data = defaults.data(forKey: Keys.profile),
              let profile = try? JSONDecoder().decode(UserProfile.self, from: data)
        else { return UserProfile() }
        return profile
    }

    // MARK: - Stats

    static func saveStats(_ stats: UserStats) {
        if let data = try? JSONEncoder().encode(stats) {
            defaults.set(data, forKey: Keys.stats)
        }
    }

    static func loadStats() -> UserStats {
        guard let data = defaults.data(forKey: Keys.stats),
              let stats = try? JSONDecoder().decode(UserStats.self, from: data)
        else { return UserStats() }
        return stats
    }

    /// Erases every trace of the account (used by "Delete account").
    static func wipeAllData() {
        clearAllShields()
        defaults.removePersistentDomain(forName: appGroupID)
    }
}

extension DeviceActivityName {
    static let dailyLimit = Self("sukoon.dailyLimit")
}

extension DeviceActivityEvent.Name {
    static let listeningLimitReached = Self("sukoon.listeningLimitReached")
}
