import Foundation

public enum SubmissionError: Error, Hashable, Sendable {
    case invalidAnswers([AnswerIssue])
}

public struct FormSession: Equatable, Sendable {

    public static let otherChoiceId = "other"

    public let questionnaire: Questionnaire
    public let language: String
    public let startedAt: Date
    public private(set) var answers: [String: AnswerValue] = [:]
    public private(set) var otherTexts: [String: String] = [:]

    public init(questionnaire: Questionnaire, language: String? = nil, startedAt: Date = Date()) {
        self.questionnaire = questionnaire
        self.language = language ?? questionnaire.defaultLanguage
        self.startedAt = startedAt
    }

    public func question(with id: String) -> Question? {
        questionnaire.sections.flatMap(\.questions).first { $0.id == id }
    }

    public mutating func setAnswer(_ value: AnswerValue, for questionId: String) -> Bool {
        guard let question = question(with: questionId), value.fits(question.type) else {
            return false
        }

        answers[questionId] = value
        return true
    }

    public mutating func clearAnswer(for questionId: String) {
        answers[questionId] = nil
        otherTexts[questionId] = nil
    }

    public mutating func setOtherText(_ text: String, for questionId: String) -> Bool {
        guard question(with: questionId)?.type.choiceOptions?.allowOther == true else {
            return false
        }

        otherTexts[questionId] = text.isEmpty ? nil : text
        return true
    }

    public func hasSelectedOther(for questionId: String) -> Bool {
        switch answers[questionId] {
        case .string(let id): id == Self.otherChoiceId
        case .list(let ids): ids.contains(Self.otherChoiceId)
        default: false
        }
    }

    public var visibleQuestions: [Question] {
        visibility().questions
    }

    public var visibleAnswers: [String: AnswerValue] {
        visibility().answers
    }

    public var visibleSections: [QuestionnaireSection] {
        let ids = Set(visibleQuestions.map(\.id))
        return questionnaire.sections.filter { section in
            section.questions.contains { ids.contains($0.id) }
        }
    }

    public func visibleQuestions(in section: QuestionnaireSection) -> [Question] {
        let ids = Set(visibleQuestions.map(\.id))
        return section.questions.filter { ids.contains($0.id) }
    }

    public var issues: [AnswerIssue] {
        visibleQuestions.flatMap { question in
            check(question).map { AnswerIssue(questionId: question.id, kind: $0) }
        }
    }

    public var canSubmit: Bool {
        issues.isEmpty
    }

    public func makeResponse(id: UUID = UUID(), submittedAt: Date = Date()) throws -> Response {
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

    private func visibility() -> (questions: [Question], answers: [String: AnswerValue]) {
        var questions: [Question] = []
        var shownAnswers: [String: AnswerValue] = [:]

        for section in questionnaire.sections where isShown(section.showIf, with: shownAnswers) {
            for question in section.questions where isShown(question.showIf, with: shownAnswers) {
                if case .unknown = question.type { continue }
                questions.append(question)
                shownAnswers[question.id] = answers[question.id]
            }
        }

        return (questions, shownAnswers)
    }

    private func isShown(_ condition: Condition?, with answers: [String: AnswerValue]) -> Bool {
        guard let condition else {
            return true
        }
        return ConditionEvaluator.evaluate(condition, answers: answers)
    }

    private func check(_ question: Question) -> [AnswerIssue.Kind] {
        guard let answer = answers[question.id], !answer.isEmpty else {
            return question.isRequired ? [.required] : []
        }

        var issues = AnswerValidator.validate(answer, for: question, choices: questionnaire.choices(for: question))
        if hasSelectedOther(for: question.id), otherTexts[question.id] == nil {
            issues.append(.missingOtherText)
        }
        return issues
    }
}

private extension AnswerValue {
    func fits(_ type: QuestionType) -> Bool {
        switch (self, type) {
        case (.string, .text), (.string, .date), (.string, .singleChoice),
             (.number, .integer), (.number, .decimal), (.number, .rating),
             (.bool, .boolean), (.list, .multipleChoice): true
        default: false
        }
    }
}
