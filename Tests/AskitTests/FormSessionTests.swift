import Testing
@testable import Askit

@Suite("FormSession")
struct FormSessionTests {

    let questions = """
        [
          { "id": "hasPet", "type": "boolean", "text": "Do you have a pet?", "required": true },
          { "id": "petName", "type": "text", "text": "What is its name?", "required": true,
            "showIf": { "question": "hasPet", "operator": "equals", "value": true } }
        ]
        """

    @Test func questionVisibilityUpdatesWhenConditionChanges() throws {
        var session = FormSession(questionnaire: try makeQuestionnaire(questions: questions))
        #expect(session.visibleQuestions.map(\.id) == ["hasPet"])

        _ = session.setAnswer(.bool(true), for: "hasPet")
        #expect(session.visibleQuestions.map(\.id) == ["hasPet", "petName"])

        _ = session.setAnswer(.bool(false), for: "hasPet")
        #expect(session.visibleQuestions.map(\.id) == ["hasPet"])
    }

    @Test func issueClearsAfterAnswering() throws {
        var session = FormSession(questionnaire: try makeQuestionnaire(questions: questions))
        _ = session.setAnswer(.bool(true), for: "hasPet")
        #expect(session.issues == [AnswerIssue(questionId: "petName", kind: .required)])

        _ = session.setAnswer(.string("Cake"), for: "petName")
        #expect(session.issues.isEmpty)
    }

    @Test func responseSkipsHiddenAnswers() throws {
        var session = FormSession(questionnaire: try makeQuestionnaire(questions: questions))
        _ = session.setAnswer(.bool(true), for: "hasPet")
        _ = session.setAnswer(.string("Cake"), for: "petName")
        _ = session.setAnswer(.bool(false), for: "hasPet")

        let response = try session.makeResponse()

        #expect(response.questionnaireId == "test")
        #expect(response.questionnaireVersion == 1)
        #expect(response.answers.map(\.questionId) == ["hasPet"])
        #expect(session.answers["petName"] == .string("Cake"))
    }

    @Test func responseIsNotMadeWithIssues() throws {
        let session = FormSession(questionnaire: try makeQuestionnaire(questions: questions))

        #expect(throws: SubmissionError.self) {
            try session.makeResponse()
        }
    }

    @Test func draftRestoresAnswers() throws {
        let questionnaire = try makeQuestionnaire(questions: questions)
        var session = FormSession(questionnaire: questionnaire, language: "en")
        _ = session.setAnswer(.bool(true), for: "hasPet")
        _ = session.setAnswer(.string("Cake"), for: "petName")

        let restored = try FormSession(questionnaire: questionnaire, draft: session.makeDraft())

        #expect(restored.answers == session.answers)
        #expect(restored.language == "en")
        #expect(restored.startedAt == session.startedAt)
    }

    @Test func draftFromOtherVersionIsRejected() throws {
        let session = FormSession(questionnaire: try makeQuestionnaire(questions: questions, version: 1))
        let newer = try makeQuestionnaire(questions: questions, version: 2)

        #expect(throws: DraftError.self) {
            try FormSession(questionnaire: newer, draft: session.makeDraft())
        }
    }
}
