import Foundation
import Testing
@testable import Askit

@Test func decodesQuestionnaire() throws {
    let questionnaire = try makeQuestionnaire(questions: """
        [
          { "id": "age", "type": "integer", "text": "Age", "required": true }
        ]
        """)

    let question = try #require(questionnaire.sections.first?.questions.first)
    #expect(question.id == "age")
    #expect(question.type == .integer)
    #expect(question.isRequired)
}

@Test func missingRequiredAnswerBlocksSubmit() throws {
    let questionnaire = try makeQuestionnaire(questions: """
        [
          { "id": "age", "type": "integer", "text": "Age", "required": true }
        ]
        """)
    let session = FormSession(questionnaire: questionnaire)

    #expect(session.issues == [AnswerIssue(questionId: "age", kind: .required)])
    #expect(!session.canSubmit)
}

@Test(arguments: [
    ("\"uk\"", ["uk"]),
    ("[\"en\", \"uk\"]", ["en", "uk"])
])
func decodesLanguages(json: String, expected: [String]) throws {
    let questionnaire = try makeQuestionnaire(questions: "[]", language: json)

    #expect(questionnaire.languages == expected)
    #expect(questionnaire.defaultLanguage == expected.first)
}

@Test func rejectsEmptyLanguages() {
    #expect(throws: DecodingError.self) {
        try makeQuestionnaire(questions: "[]", language: "[]")
    }
}
