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

@Test func requiredQuestionWithoutAnswerBlocksSubmit() throws {
    let questionnaire = try makeQuestionnaire(questions: """
        [
          { "id": "age", "type": "integer", "text": "Age", "required": true }
        ]
        """)
    let session = FormSession(questionnaire: questionnaire)

    #expect(session.issues == [AnswerIssue(questionId: "age", kind: .required)])
    #expect(!session.canSubmit)
}
