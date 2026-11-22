import Foundation

public struct Draft: Codable, Hashable, Sendable {
    public let questionnaireId: String
    public let questionnaireVersion: Int
    public let language: String
    public let startedAt: Date
    public let savedAt: Date
    public let answers: [String: AnswerValue]
    public let otherTexts: [String: String]
}

public enum DraftError: Error, Hashable, Sendable {
    case questionnaireMismatch(expected: String, version: Int)
}

public extension FormSession {

    init(questionnaire: Questionnaire, draft: Draft) throws {
        guard draft.questionnaireId == questionnaire.id,
              draft.questionnaireVersion == questionnaire.version else {
            throw DraftError.questionnaireMismatch(expected: draft.questionnaireId, version: draft.questionnaireVersion)
        }

        self.init(questionnaire: questionnaire, language: draft.language, startedAt: draft.startedAt)

        for (questionId, value) in draft.answers {
            _ = setAnswer(value, for: questionId)
        }
        for (questionId, text) in draft.otherTexts {
            _ = setOtherText(text, for: questionId)
        }
    }

    func makeDraft(savedAt: Date = Date()) -> Draft {
        Draft(
            questionnaireId: questionnaire.id,
            questionnaireVersion: questionnaire.version,
            language: language,
            startedAt: startedAt,
            savedAt: savedAt,
            answers: answers,
            otherTexts: otherTexts
        )
    }
}
