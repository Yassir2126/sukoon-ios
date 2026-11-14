import Foundation

struct Badge: Identifiable {
    let id: String
    let name: String
    let icon: String
    let detail: String
    let isEarned: (UserStats, UserProgress) -> Bool
}

/// The full badge catalog — milestones across knowledge, streaks,
/// discipline, and the journey itself.
enum Badges {
    static let all: [Badge] = [
        // Journey
        Badge(id: "bismillah", name: "Bismillah", icon: "leaf.fill",
              detail: loc("Started your journey", "Ton voyage a commencé")) { s, _ in s.startDate != nil },
        Badge(id: "week-on-path", name: loc("First Week", "Première Semaine"), icon: "calendar",
              detail: loc("7 days on the path", "7 jours sur le chemin")) { s, _ in s.daysOnPath >= 7 },
        Badge(id: "month-on-path", name: loc("One Month In", "Un Mois Complet"), icon: "calendar.badge.checkmark",
              detail: loc("30 days on the path", "30 jours sur le chemin")) { s, _ in s.daysOnPath >= 30 },
        Badge(id: "regular", name: loc("Faithful Visitor", "Visiteur Fidèle"), icon: "figure.walk",
              detail: loc("Checked in on 30 different days", "Présent 30 jours différents")) { s, _ in s.daysUsed >= 30 },

        // Knowledge
        Badge(id: "first-quiz", name: loc("Student", "Étudiant"), icon: "book.fill",
              detail: loc("Took your first quiz", "Premier quiz passé")) { s, _ in s.quizzesTaken >= 1 },
        Badge(id: "first-pass", name: loc("Seeker of Knowledge", "Chercheur de Savoir"), icon: "book.closed.fill",
              detail: loc("Passed your first quiz", "Premier quiz réussi")) { s, _ in s.quizzesPassed >= 1 },
        Badge(id: "pass-10", name: loc("Dedicated Student", "Étudiant Dévoué"), icon: "books.vertical.fill",
              detail: loc("Passed 10 quizzes", "10 quiz réussis")) { s, _ in s.quizzesPassed >= 10 },
        Badge(id: "pass-25", name: loc("Scholar in Training", "Savant en Devenir"), icon: "graduationcap.fill",
              detail: loc("Passed 25 quizzes", "25 quiz réussis")) { s, _ in s.quizzesPassed >= 25 },
        Badge(id: "pass-50", name: "Talib al-Ilm", icon: "building.columns.fill",
              detail: loc("Passed 50 quizzes", "50 quiz réussis")) { s, _ in s.quizzesPassed >= 50 },
        Badge(id: "perfect", name: loc("Flawless", "Sans Faute"), icon: "checkmark.seal.fill",
              detail: loc("Scored a perfect 10/10", "Un 10/10 parfait")) { s, _ in (s.perfectQuizzes ?? 0) >= 1 },
        Badge(id: "perfect-5", name: loc("Mastermind", "Esprit Brillant"), icon: "crown.fill",
              detail: loc("5 perfect quizzes", "5 quiz parfaits")) { s, _ in (s.perfectQuizzes ?? 0) >= 5 },
        Badge(id: "questions-100", name: loc("Curious Mind", "Esprit Curieux"), icon: "questionmark.circle.fill",
              detail: loc("Answered 100 questions", "100 questions répondues")) { s, _ in s.questionsAnswered >= 100 },
        Badge(id: "questions-500", name: loc("Encyclopedia", "Encyclopédie"), icon: "brain.head.profile",
              detail: loc("Answered 500 questions", "500 questions répondues")) { s, _ in s.questionsAnswered >= 500 },
        Badge(id: "sharp", name: loc("Sharp Mind", "Esprit Vif"), icon: "target",
              detail: loc("90% accuracy over 100+ answers", "90 % de précision sur 100+ réponses")) { s, _ in s.questionsAnswered >= 100 && s.accuracy >= 90 },

        // Clean days & streaks
        Badge(id: "clean-1", name: loc("First Light", "Première Lueur"), icon: "sunrise.fill",
              detail: loc("Your first clean day", "Ton premier jour sans musique")) { s, _ in s.cleanDays >= 1 },
        Badge(id: "streak-3", name: loc("Kindling", "Étincelle"), icon: "flame",
              detail: loc("3-day clean streak", "3 jours d'affilée sans musique")) { s, _ in s.cleanStreak() >= 3 },
        Badge(id: "streak-7", name: loc("Steady Flame", "Flamme Constante"), icon: "flame.fill",
              detail: loc("7-day clean streak", "7 jours d'affilée sans musique")) { s, _ in s.cleanStreak() >= 7 },
        Badge(id: "streak-14", name: "Sabr", icon: "hourglass",
              detail: loc("14-day clean streak", "14 jours d'affilée sans musique")) { s, _ in s.cleanStreak() >= 14 },
        Badge(id: "streak-30", name: "Istiqamah", icon: "mountain.2.fill",
              detail: loc("30-day clean streak", "30 jours d'affilée sans musique")) { s, _ in s.cleanStreak() >= 30 },
        Badge(id: "streak-90", name: loc("Transformed", "Transformé"), icon: "sparkles",
              detail: loc("90-day clean streak", "90 jours d'affilée sans musique")) { s, _ in s.cleanStreak() >= 90 },
        Badge(id: "clean-50", name: loc("Collector of Light", "Collectionneur de Lumière"), icon: "sun.max.fill",
              detail: loc("50 clean days in total", "50 jours sans musique au total")) { s, _ in s.cleanDays >= 50 },

        // Discipline
        Badge(id: "self-control", name: loc("Self-Control", "Maîtrise de Soi"), icon: "hand.raised.fill",
              detail: loc("Ended a session early by choice", "Session terminée en avance par choix")) { s, _ in (s.earlyReblocks ?? 0) >= 1 },
        Badge(id: "iron-will", name: loc("Iron Will", "Volonté de Fer"), icon: "shield.fill",
              detail: loc("Ended 5 sessions early", "5 sessions terminées en avance")) { s, _ in (s.earlyReblocks ?? 0) >= 5 },
        Badge(id: "urge-1", name: loc("First Victory", "Première Victoire"), icon: "wind",
              detail: loc("Breathed through an urge", "Une envie surmontée en respirant")) { s, _ in (s.urgesResisted ?? 0) >= 1 },
        Badge(id: "urge-10", name: loc("Stronghold", "Forteresse"), icon: "checkmark.shield.fill",
              detail: loc("Resisted 10 urges", "10 envies résistées")) { s, _ in (s.urgesResisted ?? 0) >= 10 },
        Badge(id: "honest", name: "As-Sadiq", icon: "heart.text.square.fill",
              detail: loc("Honestly logged a slip", "Un écart avoué avec honnêteté")) { s, _ in (s.slipsLogged ?? 0) >= 1 },

        // Levels
        Badge(id: "level-3", name: loc("Committed", "Engagé"), icon: "chart.line.uptrend.xyaxis",
              detail: loc("Reached Level 3", "Niveau 3 atteint")) { _, p in p.level >= 3 },
        Badge(id: "level-6", name: loc("Resilient", "Résilient"), icon: "bolt.fill",
              detail: loc("Reached Level 6", "Niveau 6 atteint")) { _, p in p.level >= 6 },
        Badge(id: "level-9", name: loc("Music-Free", "Libéré"), icon: "moon.stars.fill",
              detail: loc("Reached the final level", "Niveau final atteint")) { _, p in p.level >= 9 },
    ]

    static func byID(_ id: String) -> Badge? {
        all.first { $0.id == id }
    }
}
