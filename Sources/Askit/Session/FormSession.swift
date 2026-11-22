import Foundation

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
