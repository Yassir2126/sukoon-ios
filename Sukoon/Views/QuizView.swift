import SwiftUI

struct QuizView: View {
    let onFinish: (Bool) -> Void

    @EnvironmentObject private var progressStore: ProgressStore

    @State private var questions: [QuizQuestion] = []
    @State private var currentIndex = 0
    @State private var selectedOption: Int?
    @State private var correctCount = 0
    @State private var finished = false
    @State private var resultPop = false
    @State private var correctPulse = false

    private var passed: Bool { correctCount >= QuizManager.passingScore }

    var body: some View {
        NavigationStack {
            Group {
                if finished {
                    results
                } else if questions.isEmpty {
                    ProgressView()
                        .tint(Theme.lime)
                } else {
                    questionPage
                }
            }
            .task {
                if questions.isEmpty {
                    questions = QuizManager.makeQuiz(level: progressStore.progress.level)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AnimatedGradientBackground(style: .dark))
            .navigationTitle(loc("Unlock Quiz", "Quiz de déblocage"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Theme.night, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(loc("Cancel", "Annuler")) { onFinish(false) }
                        .foregroundStyle(Theme.lime)
                }
            }
        }
    }

    private var questionPage: some View {
        let question = questions[currentIndex]
        return VStack(alignment: .leading, spacing: 16) {
            ProgressView(value: Double(currentIndex), total: Double(questions.count))
                .tint(Theme.lime)

            Text(loc("QUESTION \(currentIndex + 1) OF \(questions.count)", "QUESTION \(currentIndex + 1) SUR \(questions.count)"))
                .font(.caption)
                .tracking(2.5)
                .foregroundStyle(Theme.pale.opacity(0.6))

            Text(question.question)
                .font(.title3.bold())
                .fontDesign(.serif)
                .foregroundStyle(Theme.pale)
                .frame(maxWidth: .infinity, alignment: .leading)

            ForEach(question.options.indices, id: \.self) { index in
                optionButton(question: question, index: index)
            }

            Spacer(minLength: 0)

            feedbackZone(question: question)
        }
        .padding()
    }

    private func optionButton(question: QuizQuestion, index: Int) -> some View {
        Button {
            guard selectedOption == nil else { return }
            selectedOption = index
            if index == question.answerIndex {
                correctCount += 1
                Haptics.success()
                correctPulse = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { correctPulse = false }
            } else {
                Haptics.error()
            }
        } label: {
            HStack {
                Text(question.options[index])
                    .multilineTextAlignment(.leading)
                    .foregroundStyle(optionForeground(index: index))
                Spacer()
                if let selected = selectedOption {
                    if index == question.answerIndex {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(Theme.lime)
                    } else if index == selected {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.red.opacity(0.9))
                    }
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(optionBackground(index: index))
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .darkCardShadow()
        }
        .buttonStyle(.plain)
        // Scale doesn't affect layout, so this pulse moves nothing else on screen.
        .scaleEffect(correctPulse && index == question.answerIndex ? 1.05 : 1)
        .animation(.spring(response: 0.3, dampingFraction: 0.45), value: correctPulse)
    }

    /// Fixed-height area: the explanation and Next button appear inside it,
    /// so the question and options above never move.
    private func feedbackZone(question: QuizQuestion) -> some View {
        VStack(spacing: 10) {
            if selectedOption != nil {
                if let explanation = question.explanation {
                    VStack(alignment: .leading, spacing: 6) {
                        Label(loc("Did you know?", "Le savais-tu ?"), systemImage: "lightbulb.fill")
                            .font(.caption.bold())
                            .foregroundStyle(Theme.lime)
                        Text(explanation)
                            .font(.footnote)
                            .foregroundStyle(Theme.pale.opacity(0.9))
                            .lineLimit(4)
                            .minimumScaleFactor(0.8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.darkCard)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }

                Button(currentIndex + 1 < questions.count ? loc("Next question", "Question suivante") : loc("See results", "Voir le résultat")) {
                    advance()
                }
                .font(.headline)
                .foregroundStyle(Theme.night)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Theme.lime)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
        .frame(height: 176, alignment: .bottom)
    }

    private func optionForeground(index: Int) -> Color {
        guard let _ = selectedOption else { return Theme.pale }
        return index == questions[currentIndex].answerIndex ? Theme.lime : Theme.pale
    }

    private func optionBackground(index: Int) -> Color {
        guard let selected = selectedOption else { return Theme.darkCard }
        if index == questions[currentIndex].answerIndex { return Theme.lime.opacity(0.2) }
        if index == selected { return .red.opacity(0.25) }
        return Theme.darkCard
    }

    private func advance() {
        selectedOption = nil
        correctPulse = false
        if currentIndex + 1 < questions.count {
            currentIndex += 1
        } else {
            finished = true
            if passed { Haptics.success() }
            progressStore.recordQuizAttempt(correct: correctCount, total: questions.count, passed: passed)
        }
    }

    private var results: some View {
        VStack(spacing: 20) {
            Spacer()
            Text(passed ? "🎉" : "📖")
                .font(.system(size: 64))
                .scaleEffect(resultPop ? 1 : 0.2)
                .rotationEffect(.degrees(resultPop ? 0 : -20))
                .onAppear {
                    resultPop = false
                    withAnimation(.spring(duration: 0.6, bounce: 0.55)) { resultPop = true }
                }
            Text(passed ? "Ma shaa Allah!" : loc("Keep learning", "Continue d\u{2019}apprendre"))
                .font(.title.bold())
                .fontDesign(.serif)
                .foregroundStyle(Theme.pale)
            Text(loc("You answered \(correctCount) of \(questions.count) correctly. ", "Tu as répondu correctement à \(correctCount) questions sur \(questions.count). ") + (passed ? loc("Your listening session is unlocked.", "Ta session d\u{2019}écoute est débloquée.") : loc("You need \(QuizManager.passingScore) correct answers to unlock. Review and try again.", "Il faut \(QuizManager.passingScore) bonnes réponses pour débloquer. Révise et réessaie.")))
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.pale.opacity(0.7))
            Spacer()
            if !passed {
                if progressStore.isQuizCoolingDown {
                    Text(loc("Too many attempts — take a break and come back at \(progressStore.quizCooldownEndText).", "Trop de tentatives — fais une pause et reviens à \(progressStore.quizCooldownEndText)."))
                        .font(.footnote)
                        .foregroundStyle(Theme.pale.opacity(0.7))
                        .multilineTextAlignment(.center)
                } else {
                    Button(loc("Try again", "Réessayer")) {
                        questions = QuizManager.makeQuiz(level: progressStore.progress.level)
                        currentIndex = 0
                        correctCount = 0
                        finished = false
                    }
                    .font(.headline)
                    .foregroundStyle(Theme.pale)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Theme.darkCard)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .darkCardShadow()
                }
            }
            Button(passed ? loc("Start listening session", "Démarrer la session d\u{2019}écoute") : loc("Close", "Fermer")) {
                onFinish(passed)
            }
            .font(.headline)
            .foregroundStyle(Theme.night)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Theme.lime)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .darkCardShadow()
        }
        .padding(32)
    }
}
