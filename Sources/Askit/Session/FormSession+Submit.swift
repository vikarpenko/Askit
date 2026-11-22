import Foundation

public enum SubmissionError: Error, Hashable, Sendable {
    case invalidAnswers([AnswerIssue])
}

public extension FormSession {

    var issues: [AnswerIssue] {
        visibleQuestions.flatMap { question in
            check(question).map { AnswerIssue(questionId: question.id, kind: $0) }
        }
    }

    var canSubmit: Bool {
        issues.isEmpty
    }

    func makeResponse(id: UUID = UUID(), submittedAt: Date = Date()) throws -> Response {
        let issues = issues
        guard issues.isEmpty else {
            throw SubmissionError.invalidAnswers(issues)
        }

        return Response(
            id: id,
            questionnaireId: questionnaire.id,
            questionnaireVersion: questionnaire.version,
            language: language,
            startedAt: startedAt,
            submittedAt: submittedAt,
            answers: visibleQuestions.compactMap { question in
                guard let value = answers[question.id] else { return nil }
                let otherText = hasSelectedOther(for: question.id) ? otherTexts[question.id] : nil
                return Answer(questionId: question.id, value: value, otherText: otherText)
            }
        )
    }
}

private extension FormSession {
    func check(_ question: Question) -> [AnswerIssue.Kind] {
        guard let answer = answers[question.id], !answer.isEmpty else {
            return question.isRequired ? [.required] : []
        }

        var issues = AnswerValidator.validate(answer, for: question)
        if hasSelectedOther(for: question.id), otherTexts[question.id] == nil {
            issues.append(.missingOtherText)
        }
        return issues
    }
}
