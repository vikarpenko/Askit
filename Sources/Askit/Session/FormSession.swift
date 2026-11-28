import Foundation

/// The state of a questionnaire being filled in: answers, visible questions and issues.
///
/// Use it to build your own UI, or use `FormView`.
public struct FormSession: Equatable, Sendable {

    /// The questionnaire being filled in.
    public let questionnaire: Questionnaire

    /// The language texts are shown in.
    public let language: String

    /// The date the user started filling the questionnaire.
    public let startedAt: Date

    /// Answers by question id, including answers to hidden questions.
    public private(set) var answers: [String: AnswerValue] = [:]

    /// Texts entered for the "Other" choice, by question id.
    public private(set) var otherTexts: [String: String] = [:]

    /// Creates an empty session.
    ///
    /// - Parameters:
    ///   - questionnaire: The questionnaire to fill in.
    ///   - language: The preferred language. If it is not in ``Questionnaire/languages``,
    ///     the questionnaire's default language is used.
    ///   - startedAt: The start date.
    public init(questionnaire: Questionnaire, language: String? = nil, startedAt: Date = Date()) {
        self.questionnaire = questionnaire
        self.startedAt = startedAt

        if let language, questionnaire.languages.contains(language) {
            self.language = language
        } else {
            self.language = questionnaire.defaultLanguage
        }
    }

    /// Saves an answer.
    ///
    /// - Parameters:
    ///   - value: The answer to save.
    ///   - questionId: The question to answer.
    /// - Returns: `false` if the question does not exist or the value does not fit its type.
    public mutating func setAnswer(_ value: AnswerValue, for questionId: String) -> Bool {
        guard let question = question(with: questionId), question.type.accepts(value) else {
            return false
        }

        answers[questionId] = value
        return true
    }

    /// Saves the text for the "Other" choice. An empty text removes it.
    ///
    /// - Parameters:
    ///   - text: The text entered by the user.
    ///   - questionId: The question with the "Other" choice.
    /// - Returns: `false` if the question does not allow "Other".
    public mutating func setOtherText(_ text: String, for questionId: String) -> Bool {
        guard question(with: questionId)?.type.choiceOptions?.allowOther == true else {
            return false
        }

        otherTexts[questionId] = text.isEmpty ? nil : text
        return true
    }

    /// Clears the answer, including any custom "Other" text.
    ///
    /// - Parameter questionId: The question to clear.
    public mutating func clearAnswer(for questionId: String) {
        answers[questionId] = nil
        otherTexts[questionId] = nil
    }

    /// Questions visible based on the current answers.
    public var visibleQuestions: [Question] {
        var questions: [Question] = []
        var shownAnswers: [String: AnswerValue] = [:]

        for section in questionnaire.sections where isShown(section.showIf, with: shownAnswers) {
            for question in section.questions where isShown(question.showIf, with: shownAnswers) {
                questions.append(question)
                shownAnswers[question.id] = answers[question.id]
            }
        }

        return questions
    }

    /// Sections with at least one visible question.
    public var visibleSections: [QuestionnaireSection] {
        let ids = Set(visibleQuestions.map(\.id))
        return questionnaire.sections.filter { section in
            section.questions.contains { ids.contains($0.id) }
        }
    }

    /// The visible questions of one section.
    ///
    /// - Parameter section: The section to filter.
    /// - Returns: The visible questions of the section, in order.
    public func visibleQuestions(in section: QuestionnaireSection) -> [Question] {
        let ids = Set(visibleQuestions.map(\.id))
        return section.questions.filter { ids.contains($0.id) }
    }

    /// Problems with the visible questions that block submitting.
    public var issues: [AnswerIssue] {
        visibleQuestions.flatMap { question in
            check(question).map { AnswerIssue(questionId: question.id, kind: $0) }
        }
    }

    /// Whether the session has no issues and can be submitted.
    public var canSubmit: Bool {
        issues.isEmpty
    }

    /// Creates a response with the answers to visible questions.
    ///
    /// - Parameters:
    ///   - id: The response identifier.
    ///   - submittedAt: The submission date.
    /// - Returns: The response ready to be sent.
    /// - Throws: ``SubmissionError/invalidAnswers(_:)`` if there are issues.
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
            answers: visibleQuestions.compactMap { answer(for: $0) }
        )
    }

    private func answer(for question: Question) -> Answer? {
        guard let value = answers[question.id], !value.isEmpty else {
            return nil
        }

        let otherText = hasSelectedOther(for: question.id) ? otherText(for: question.id) : nil
        return Answer(questionId: question.id, value: value, otherText: otherText)
    }

    private func otherText(for questionId: String) -> String? {
        let text = otherTexts[questionId]?.trimmingCharacters(in: .whitespacesAndNewlines)
        return text?.isEmpty == false ? text : nil
    }

    private func hasSelectedOther(for questionId: String) -> Bool {
        switch answers[questionId] {
        case .string(let id): id == ChoiceOptions.otherChoiceId
        case .list(let ids): ids.contains(ChoiceOptions.otherChoiceId)
        default: false
        }
    }

    private func question(with id: String) -> Question? {
        questionnaire.sections.flatMap(\.questions).first { $0.id == id }
    }

    private func isShown(_ condition: Condition?, with answers: [String: AnswerValue]) -> Bool {
        guard let condition else {
            return true
        }
        return ConditionEvaluator.isSatisfied(condition, answers: answers)
    }

    private func check(_ question: Question) -> [AnswerIssue.Kind] {
        guard let answer = answers[question.id], !answer.isEmpty else {
            return question.isRequired ? [.required] : []
        }

        var issues = AnswerValidator.validate(answer, for: question, choices: questionnaire.choices(for: question))
        if hasSelectedOther(for: question.id), otherText(for: question.id) == nil {
            issues.append(.missingOtherText)
        }

        var seen = Set<AnswerIssue.Kind>()
        return issues.filter { seen.insert($0).inserted }
    }
}

private extension QuestionType {
    func accepts(_ value: AnswerValue) -> Bool {
        switch (self, value) {
        case (.text, .string), (.date, .string),
             (.singleChoice, .string), (.multipleChoice, .list),
             (.integer, .number), (.decimal, .number),
             (.rating, .number), (.boolean, .bool): true
        default: false
        }
    }
}
