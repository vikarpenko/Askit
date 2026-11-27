import Foundation

struct Draft: Codable, Equatable, Sendable {
    let questionnaireId: String
    let questionnaireVersion: Int
    let language: String
    let startedAt: Date
    let savedAt: Date
    let answers: [String: AnswerValue]
    let otherTexts: [String: String]
}

enum DraftError: Error, Equatable, Sendable {
    case questionnaireMismatch(id: String, version: Int)
}

extension FormSession {

    init(questionnaire: Questionnaire, draft: Draft) throws {
        guard draft.questionnaireId == questionnaire.id,
              draft.questionnaireVersion == questionnaire.version else {
            throw DraftError.questionnaireMismatch(id: draft.questionnaireId, version: draft.questionnaireVersion)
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
