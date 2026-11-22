import Foundation

public struct FormSession {

    public let questionnaire: Questionnaire
    public let language: String
    public let startedAt: Date
    public private(set) var answers: [String: AnswerValue] = [:]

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
