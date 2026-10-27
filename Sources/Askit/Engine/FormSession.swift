import Foundation

public struct FormSession {

    public let questionnaire: Questionnaire
    public let startedAt: Date
    public private(set) var answers: [String: AnswerValue] = [:]

    public init(questionnaire: Questionnaire, startedAt: Date = Date()) {
        self.questionnaire = questionnaire
        self.startedAt = startedAt
    }

    public func question(with id: String) -> Question? {
        questionnaire.sections.flatMap(\.questions).first { $0.id == id }
    }

    public mutating func setAnswer(_ value: AnswerValue, for questionId: String) -> Bool {
        guard question(with: questionId) != nil else {
            return false
        }

        answers[questionId] = value
        return true
    }

    public mutating func clearAnswer(for questionId: String) {
        answers[questionId] = nil
    }

}
