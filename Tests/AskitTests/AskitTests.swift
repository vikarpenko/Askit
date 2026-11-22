import Testing
import Foundation
@testable import Askit

func makeQuestionnaire(questions: String, choiceLists: String = "[]") throws -> Questionnaire {
    let json = """
        {
          "id": "test",
          "version": 1,
          "status": "active",
          "defaultLanguage": "uk",
          "title": "Test",
          "choiceLists": \(choiceLists),
          "sections": [
            { "id": "main", "title": "Main", "questions": \(questions) }
          ]
        }
        """
    return try JSONDecoder().decode(Questionnaire.self, from: Data(json.utf8))
}

@Test func decodesQuestionnaire() throws {
    let questionnaire = try makeQuestionnaire(questions: """
        [
          { "id": "age", "type": "integer", "text": "Вік", "required": true }
        ]
        """)

    let question = try #require(questionnaire.sections.first?.questions.first)
    #expect(question.id == "age")
    #expect(question.type == .integer)
    #expect(question.isRequired)
}

@Test func requiredQuestionWithoutAnswerBlocksSubmit() throws {
    let questionnaire = try makeQuestionnaire(questions: """
        [
          { "id": "age", "type": "integer", "text": "Вік", "required": true }
        ]
        """)
    let session = FormSession(questionnaire: questionnaire)

    #expect(session.issues == [AnswerIssue(questionId: "age", kind: .required)])
    #expect(!session.canSubmit)
}
