import Foundation

enum QuizManager {
    static let questionsPerQuiz = 10
    static let passingScore = 8

    static func loadAllQuestions() -> [QuizQuestion] {
        let file = Lang.isFrench ? "questions_fr" : "questions"
        guard let url = Bundle.main.url(forResource: file, withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let questions = try? JSONDecoder().decode([QuizQuestion].self, from: data)
        else { return [] }
        return questions
    }

    /// Ten random questions matched to the user's level, options shuffled.
    /// Early levels get the basics; from level 7 the easy questions disappear.
    static func makeQuiz(level: Int = 1) -> [QuizQuestion] {
        let all = loadAllQuestions()
        var pool: [QuizQuestion]
        switch level {
        case ..<4: pool = all.filter { ($0.difficulty ?? 1) <= 2 }
        case ..<7: pool = all
        default: pool = all.filter { ($0.difficulty ?? 1) >= 2 }
        }
        if pool.count < questionsPerQuiz { pool = all }
        return Array(pool.shuffled().prefix(questionsPerQuiz)).map { q in
            let indices = Array(q.options.indices).shuffled()
            let options = indices.map { q.options[$0] }
            let answerIndex = indices.firstIndex(of: q.answerIndex) ?? 0
            return QuizQuestion(id: q.id, difficulty: q.difficulty, question: q.question,
                                options: options, answerIndex: answerIndex, explanation: q.explanation)
        }
    }
}
