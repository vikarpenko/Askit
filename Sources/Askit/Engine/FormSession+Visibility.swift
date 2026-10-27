import Foundation

public extension FormSession {
    var visibleQuestions: [Question] {
        visibility().questions
    }

    var visibleAnswers: [String: AnswerValue] {
        visibility().answers
    }

    var visibleSections: [Section] {
        let ids = Set(visibleQuestions.map(\.id))
        return questionnaire.sections.filter { section in
            section.questions.contains { ids.contains($0.id) }
        }
    }
}

private extension FormSession {
    func visibility() -> (questions: [Question], answers: [String: AnswerValue]) {
        var questions: [Question] = []
        var shownAnswers: [String: AnswerValue] = [:]

        for section in questionnaire.sections where isShown(section.showIf, given: shownAnswers) {
            for question in section.questions where isShown(question.showIf, given: shownAnswers) {
                questions.append(question)
                shownAnswers[question.id] = answers[question.id]
            }
        }

        return (questions, shownAnswers)
    }

    func isShown(_ condition: Condition?, given answers: [String: AnswerValue]) -> Bool {
        guard let condition else {
            return true
        }
        return ConditionEvaluator.evaluate(condition, answers: answers)
    }
}
