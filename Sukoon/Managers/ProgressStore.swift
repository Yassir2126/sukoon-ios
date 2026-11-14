import Foundation
import SwiftUI
import WidgetKit

/// A moment worth a full-screen animation: leveling up or unlocking a badge.
enum Celebration: Equatable, Identifiable {
    case levelUp(Int)
    case badge(String)

    var id: String {
        switch self {
        case .levelUp(let level): return "level-\(level)"
        case .badge(let badgeID): return "badge-\(badgeID)"
        }
    }
}

@MainActor
final class ProgressStore: ObservableObject {
    @Published var progress: UserProgress {
        didSet {
            SharedStore.saveProgress(progress)
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
    @Published var profile: UserProfile {
        didSet { SharedStore.saveProfile(profile) }
    }
    @Published var stats: UserStats {
        didSet {
            SharedStore.saveStats(stats)
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
    /// FIFO queue of pending celebration overlays.
    @Published var celebrations: [Celebration] = []
    /// True when the daily-advice popup should be shown (first open of the day).
    @Published var showDailyAdvice = false

    private static let adviceDayKey = "lastAdviceDay"

    init() {
        progress = SharedStore.loadProgress()
        profile = SharedStore.loadProfile()
        stats = SharedStore.loadStats()
        registerDailyOpen()
        checkBadges()
        refreshDailyAdvice()
    }

    var todaysTip: String {
        NotificationManager.dailyTip(for: Date(), profile: profile)
    }

    /// Arms the advice popup if it hasn't been shown yet today.
    /// Called at launch and whenever the app returns to the foreground.
    func refreshDailyAdvice() {
        guard progress.hasCompletedOnboarding else { return }
        if SharedStore.defaults.string(forKey: Self.adviceDayKey) != SharedStore.dayKey(Date()) {
            showDailyAdvice = true
        }
    }

    func dismissDailyAdvice() {
        SharedStore.defaults.set(SharedStore.dayKey(Date()), forKey: Self.adviceDayKey)
        showDailyAdvice = false
    }

    /// Today's allowance, personalized from the intake questionnaire.
    var dailyAllowedMinutes: Int {
        UserProgress.allowance(for: progress.level, profile: profile)
    }

    /// Consecutive days without music — the streak that actually matters.
    var cleanStreak: Int {
        stats.cleanStreak()
    }

    // MARK: - Quiz cooldown

    var isQuizCoolingDown: Bool {
        (stats.quizCooldownUntil ?? .distantPast) > Date()
    }

    var quizCooldownEndText: String {
        (stats.quizCooldownUntil ?? Date()).formatted(date: .omitted, time: .shortened)
    }

    /// Logs the day and awards XP for every completed clean day since the last visit.
    /// Opening the app earns nothing by itself — only music-free days move the level.
    private func registerDailyOpen() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        stats.days[SharedStore.dayKey(today), default: DayRecord()].opened = true

        if let last = progress.lastOpenDate {
            let lastDay = calendar.startOfDay(for: last)
            guard lastDay < today else { return } // already processed today
            var day = lastDay
            var awarded = 0
            while day < today && awarded < 30 {
                if stats.days[SharedStore.dayKey(day)]?.listened != true {
                    awardXP(15)
                    awarded += 1
                }
                guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
                day = next
            }
        }
        progress.lastOpenDate = Date()
    }

    /// Adds XP and queues a level-up celebration if the level changed.
    private func awardXP(_ amount: Int) {
        let before = progress.level
        progress.addXP(amount)
        if progress.level > before {
            celebrations.append(.levelUp(progress.level))
        }
    }

    /// Grants any newly earned badges and queues their celebrations.
    func checkBadges() {
        guard progress.hasCompletedOnboarding else { return }
        var earned = stats.earnedBadges ?? [:]
        for badge in Badges.all where earned[badge.id] == nil && badge.isEarned(stats, progress) {
            earned[badge.id] = Date()
            celebrations.append(.badge(badge.id))
        }
        if earned.count != (stats.earnedBadges ?? [:]).count {
            stats.earnedBadges = earned
        }
    }

    func recordQuizAttempt(correct: Int, total: Int, passed: Bool) {
        stats.quizzesTaken += 1
        stats.questionsAnswered += total
        stats.correctAnswers += correct
        if correct == total {
            stats.perfectQuizzes = (stats.perfectQuizzes ?? 0) + 1
        }
        if passed {
            stats.quizzesPassed += 1
            stats.quizFailCount = 0
            stats.quizCooldownUntil = nil
            stats.days[SharedStore.dayKey(Date()), default: DayRecord()].quizPassed = true
            progress.quizzesPassed += 1
            awardXP(10)
        } else {
            let fails = (stats.quizFailCount ?? 0) + 1
            if fails >= 2 {
                stats.quizCooldownUntil = Date().addingTimeInterval(30 * 60)
                stats.quizFailCount = 0
            } else {
                stats.quizFailCount = fails
            }
        }
        checkBadges()
    }

    func recordSessionStart(minutes: Int) {
        stats.sessionsStarted += 1
        stats.minutesGranted += minutes
        stats.days[SharedStore.dayKey(Date()), default: DayRecord()].listened = true
        checkBadges()
    }

    func recordEarlyReblock() {
        stats.earlyReblocks = (stats.earlyReblocks ?? 0) + 1
        checkBadges()
    }

    /// Completed the 2-minute urge exercise: small XP reward + badge check.
    func recordUrgeResisted() {
        stats.urgesResisted = (stats.urgesResisted ?? 0) + 1
        awardXP(5)
        checkBadges()
    }

    /// The user honestly admits they listened outside the app today.
    /// Marks the day (breaking the clean streak) — honesty earns a badge, never shame.
    func recordSlip() {
        stats.slipsLogged = (stats.slipsLogged ?? 0) + 1
        stats.days[SharedStore.dayKey(Date()), default: DayRecord()].listened = true
        checkBadges()
    }

    func completeOnboarding() {
        progress.hasCompletedOnboarding = true
        if stats.startDate == nil {
            stats.startDate = Date()
        }
        // The user just read plenty — start the daily advice popup tomorrow.
        SharedStore.defaults.set(SharedStore.dayKey(Date()), forKey: Self.adviceDayKey)
        checkBadges()
    }

    /// "Delete account": wipes everything and returns the app to onboarding.
    func deleteAllData() {
        SharedStore.wipeAllData()
        progress = UserProgress()
        profile = UserProfile()
        stats = UserStats()
    }
}
