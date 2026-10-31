import Foundation

public extension FormSession {
    var issues: [AnswerIssue] {
        return visibleQuestions.flatMap { question in
            check(question, answer: answers[question.id]).map {
                AnswerIssue(questionId: question.id, kind: $0)
            }
        }
    }

    var canSubmit: Bool {
        issues.isEmpty
    }
}

private extension FormSession {
    func check(_ question: Question, answer: AnswerValue?) -> [AnswerIssue.Kind] {
        guard let answer, !answer.isEmpty else {
            return question.required == true ? [.required] : []
        }
        return AnswerValidator.validate(answer, for: question)
    }
}
