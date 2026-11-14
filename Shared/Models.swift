import Foundation

/// Lightweight localization: the app ships in English and French.
enum Lang {
    static let isFrench = Locale.preferredLanguages.first?.lowercased().hasPrefix("fr") ?? false
}

/// Returns the French text when the device is set to French, English otherwise.
func loc(_ en: String, _ fr: String) -> String {
    Lang.isFrench ? fr : en
}

/// Answers from the onboarding intake questionnaire.
/// Drives the personalized reduction plan.
struct UserProfile: Codable {
    var name: String = ""
    /// How long they usually listen per day, in minutes.
    var usualDailyMinutes: Int = 240
    var reachFrequency: String = ""
    var listeningContexts: [String] = []
    var quitHistory: String = ""
    var knewRuling: String = ""
    var mainReason: String = ""
    var replacements: [String] = []
    var pace: Pace = .balanced

    enum Pace: String, Codable, CaseIterable {
        case gentle, balanced, ambitious

        var label: String {
            switch self {
            case .gentle: return loc("Gentle — ease off slowly", "Doux — réduire lentement")
            case .balanced: return loc("Balanced — steady reduction", "Équilibré — réduction régulière")
            case .ambitious: return loc("Ambitious — cut down fast", "Ambitieux — couper rapidement")
            }
        }

        /// Scales the allowance curve: the more ambitious, the smaller each level's allowance.
        var factor: Double {
            switch self {
            case .gentle: return 1.0
            case .balanced: return 0.8
            case .ambitious: return 0.6
            }
        }
    }
}

/// The user's journey progress. Levels go up as they stay consistent,
/// and the daily music allowance shrinks with each level until it reaches zero.
struct UserProgress: Codable {
    var level: Int = 1
    var xp: Int = 0
    var streakDays: Int = 0
    var lastOpenDate: Date?
    var quizzesPassed: Int = 0
    var hasCompletedOnboarding: Bool = false

    static let maxLevel = 9

    /// Fraction of the user's usual listening time allowed at each level (1...9).
    static let levelFractions: [Double] = [1.0, 0.75, 0.6, 0.5, 0.4, 0.3, 0.2, 0.1, 0.0]

    /// Daily allowance in minutes, personalized to the user's own habits:
    /// starts near their usual amount and shrinks to zero at the final level.
    static func allowance(for level: Int, profile: UserProfile) -> Int {
        let clamped = min(max(level, 1), maxLevel)
        if clamped >= maxLevel { return 0 }
        let minutes = Double(profile.usualDailyMinutes) * levelFractions[clamped - 1] * profile.pace.factor
        return max(5, Int((minutes / 5).rounded()) * 5)
    }

    static func title(for level: Int) -> String {
        switch level {
        case 1: return loc("First Step", "Premier Pas")
        case 2: return loc("Seeker", "Chercheur")
        case 3: return loc("Committed", "Engagé")
        case 4: return loc("Steadfast", "Constant")
        case 5: return loc("Disciplined", "Discipliné")
        case 6: return loc("Resilient", "Résilient")
        case 7: return loc("Almost There", "Presque Arrivé")
        case 8: return loc("Final Stretch", "Dernière Ligne")
        default: return loc("Music-Free", "Libéré")
        }
    }

    var levelTitle: String { Self.title(for: level) }
    var xpToNextLevel: Int { level * 100 }
    var isMusicFree: Bool { level >= Self.maxLevel }

    mutating func addXP(_ amount: Int) {
        xp += amount
        while level < Self.maxLevel && xp >= xpToNextLevel {
            xp -= xpToNextLevel
            level += 1
        }
    }
}

/// One calendar day of history — drives the Home calendar and the Stats page.
struct DayRecord: Codable {
    var opened = false
    var listened = false
    var quizPassed = false
}

/// Lifetime statistics, persisted on-device.
struct UserStats: Codable {
    var startDate: Date?
    var questionsAnswered = 0
    var correctAnswers = 0
    var quizzesTaken = 0
    var quizzesPassed = 0
    var sessionsStarted = 0
    /// Total listening minutes granted across all sessions (upper bound of time listened).
    var minutesGranted = 0
    /// History keyed by "yyyy-MM-dd".
    var days: [String: DayRecord] = [:]
    /// Consecutive failed quiz attempts (drives the retry cooldown).
    var quizFailCount: Int? = 0
    var quizCooldownUntil: Date? = nil
    /// Quizzes finished with a perfect 10/10.
    var perfectQuizzes: Int? = 0
    /// Times the user ended a listening session early by choice.
    var earlyReblocks: Int? = 0
    /// Badge ID → date earned.
    var earnedBadges: [String: Date]? = [:]
    /// Urge sessions completed (the 2-minute breathing exercise).
    var urgesResisted: Int? = 0
    /// Times the user honestly logged listening outside the app.
    var slipsLogged: Int? = 0

    var accuracy: Int {
        questionsAnswered == 0 ? 0 : Int((Double(correctAnswers) / Double(questionsAnswered) * 100).rounded())
    }
    var cleanDays: Int {
        days.values.filter { $0.opened && !$0.listened }.count
    }
    var daysUsed: Int {
        days.values.filter { $0.opened }.count
    }
    var daysOnPath: Int {
        guard let start = startDate else { return 0 }
        return max(1, (Calendar.current.dateComponents([.day], from: start, to: Date()).day ?? 0) + 1)
    }

    /// The longest clean run since the journey began.
    func bestCleanStreak(asOf date: Date = Date(), calendar: Calendar = .current) -> Int {
        guard let start = startDate else { return 0 }
        var best = 0
        var current = 0
        var day = calendar.startOfDay(for: start)
        let end = calendar.startOfDay(for: date)
        while day <= end {
            if days[SharedStore.dayKey(day)]?.listened == true {
                current = 0
            } else {
                current += 1
                best = max(best, current)
            }
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        return best
    }

    /// Consecutive days without a listening session, counting back from today.
    /// Today counts as long as no session has started yet.
    func cleanStreak(asOf date: Date = Date(), calendar: Calendar = .current) -> Int {
        guard let start = startDate else { return 0 }
        let startDay = calendar.startOfDay(for: start)
        var day = calendar.startOfDay(for: date)
        var streak = 0
        while day >= startDay {
            if days[SharedStore.dayKey(day)]?.listened == true { break }
            streak += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return streak
    }
}

extension Int {
    /// 195 → "3h 15m", 45 → "45m"
    var asHoursMinutes: String {
        if self >= 60 {
            let h = self / 60, m = self % 60
            return m == 0 ? "\(h)h" : "\(h)h \(m)m"
        }
        return "\(self)m"
    }
}

struct QuizQuestion: Codable, Identifiable, Equatable {
    let id: Int
    var difficulty: Int? = 1
    let question: String
    let options: [String]
    let answerIndex: Int
    var explanation: String? = nil
}
