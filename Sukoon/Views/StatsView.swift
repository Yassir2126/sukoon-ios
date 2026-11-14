import SwiftUI

struct StatsView: View {
    @EnvironmentObject private var progressStore: ProgressStore

    private var stats: UserStats { progressStore.stats }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text(loc("YOUR STATS", "TES STATISTIQUES"))
                    .font(.caption)
                    .tracking(2.5)
                    .foregroundStyle(Theme.deep.opacity(0.6))
                    .padding(.top, 8)

                Text(loc("The journey in numbers", "Le voyage en chiffres"))
                    .font(.title2.bold())
                    .fontDesign(.serif)
                    .foregroundStyle(Theme.deep)

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                    StatCard(icon: "headphones", value: stats.minutesGranted.asHoursMinutes, label: loc("Music time used", "Temps de musique utilisé"))
                    StatCard(icon: "leaf.fill", value: "\(stats.cleanDays)", label: loc("Clean days", "Jours sans musique"))
                    StatCard(icon: "flame.fill", value: "\(progressStore.cleanStreak)", label: loc("Clean day streak", "Série de jours sans musique"))
                    StatCard(icon: "chart.line.uptrend.xyaxis", value: loc("Level \(progressStore.progress.level)", "Niveau \(progressStore.progress.level)"), label: progressStore.progress.levelTitle)
                    StatCard(icon: "questionmark.circle.fill", value: "\(stats.questionsAnswered)", label: loc("Questions answered", "Questions répondues"))
                    StatCard(icon: "checkmark.circle.fill", value: "\(stats.correctAnswers)", label: loc("Correct answers", "Bonnes réponses"))
                    StatCard(icon: "percent", value: "\(stats.accuracy)%", label: loc("Quiz accuracy", "Précision aux quiz"))
                    StatCard(icon: "trophy.fill", value: "\(stats.quizzesPassed) / \(stats.quizzesTaken)", label: loc("Quizzes passed", "Quiz réussis"))
                    StatCard(icon: "play.circle.fill", value: "\(stats.sessionsStarted)", label: loc("Listening sessions", "Sessions d'écoute"))
                    StatCard(icon: "hourglass", value: progressStore.dailyAllowedMinutes.asHoursMinutes, label: loc("Current daily limit", "Limite quotidienne actuelle"))
                }

                if let start = stats.startDate {
                    journeyCard(start: start)
                }
            }
            .padding()
        }
        .background(AnimatedGradientBackground())
    }

    private func journeyCard(start: Date) -> some View {
        let days = max(1, (Calendar.current.dateComponents([.day], from: start, to: Date()).day ?? 0) + 1)
        return VStack(spacing: 6) {
            Text(loc("ON THE PATH SINCE", "SUR LE CHEMIN DEPUIS"))
                .font(.caption)
                .tracking(2.5)
                .foregroundStyle(Theme.deep.opacity(0.6))
            Text(start.formatted(date: .long, time: .omitted))
                .font(.title3.bold())
                .fontDesign(.serif)
                .foregroundStyle(Theme.deep)
            Text(loc("Day \(days) of your journey — keep going.", "Jour \(days) de ton voyage — continue."))
                .font(.caption)
                .foregroundStyle(Theme.deep.opacity(0.7))
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .cardShadow()
    }
}

private struct StatCard: View {
    let icon: String
    let value: String
    let label: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.body)
                .foregroundStyle(Theme.deep)
                .frame(width: 34, height: 34)
                .background(Theme.lime.opacity(0.55))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            Text(value)
                .font(.title3.bold())
                .foregroundStyle(Theme.deep)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(label)
                .font(.caption)
                .foregroundStyle(Theme.deep.opacity(0.65))
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .cardShadow()
    }
}
