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
    
    func makeResponse(id: UUID = UUID(), submittedAt: Date = Date()) -> Response {
        return Response(
            id: id,
            questionnaireId: questionnaire.id,
            questionnaireVersion: questionnaire.version,
            language: language,
            startedAt: startedAt,
            submittedAt: submittedAt,
            answers: visibleQuestions.compactMap { question in
                guard let value = answers[question.id] else { return nil }
                return Answer(questionId: question.id, value: value, otherText: nil)
            }
        )
    }
}

private extension FormSession {
    func check(_ question: Question, answer: AnswerValue?) -> [AnswerIssue.Kind] {
        guard let answer, !answer.isEmpty else {
            return question.isRequired ? [.required] : []
        }
        return AnswerValidator.validate(answer, for: question)
    }
}
