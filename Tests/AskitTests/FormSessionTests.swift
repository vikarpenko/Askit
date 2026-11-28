import Testing
@testable import Askit

@Suite("FormSession")
struct FormSessionTests {

    let questions = """
        [
          { "id": "hasPet",
            "type": "boolean",
            "text": "Do you have a pet?",
            "required": true },

          { "id": "petName",
            "type": "text",
            "text": "What is its name?",
            "required": true,
            "showIf": { "question": "hasPet",
                        "operator": "equals",
                        "value": true } }
        ]
        """

    @Test func updatesQuestionVisibility() throws {
        var session = FormSession(questionnaire: try makeQuestionnaire(questions: questions))
        #expect(session.visibleQuestions.map(\.id) == ["hasPet"])

        _ = session.setAnswer(.bool(true), for: "hasPet")
        #expect(session.visibleQuestions.map(\.id) == ["hasPet", "petName"])

        _ = session.setAnswer(.bool(false), for: "hasPet")
        #expect(session.visibleQuestions.map(\.id) == ["hasPet"])
    }

    @Test func clearsIssueAfterAnswering() throws {
        var session = FormSession(questionnaire: try makeQuestionnaire(questions: questions))
        _ = session.setAnswer(.bool(true), for: "hasPet")
        #expect(session.issues == [AnswerIssue(questionId: "petName", kind: .required)])

        _ = session.setAnswer(.string("Cake"), for: "petName")
        #expect(session.issues.isEmpty)
    }

    @Test func skipsHiddenAnswers() throws {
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

    @Test func blocksInvalidResponse() throws {
        let session = FormSession(questionnaire: try makeQuestionnaire(questions: questions))

        #expect(throws: SubmissionError.self) {
            try session.makeResponse()
        }
    }

    @Test func restoresDraft() throws {
        let questionnaire = try makeQuestionnaire(questions: questions, language: #"["uk", "en"]"#)
        var session = FormSession(questionnaire: questionnaire, language: "en")
        _ = session.setAnswer(.bool(true), for: "hasPet")
        _ = session.setAnswer(.string("Cake"), for: "petName")

        let restored = try FormSession(questionnaire: questionnaire, draft: session.makeDraft())

        #expect(restored.answers == session.answers)
        #expect(restored.language == "en")
        #expect(restored.startedAt == session.startedAt)
    }

    @Test func rejectsOutdatedDraft() throws {
        let session = FormSession(questionnaire: try makeQuestionnaire(questions: questions, version: 1))
        let newer = try makeQuestionnaire(questions: questions, version: 2)

        #expect(throws: DraftError.self) {
            try FormSession(questionnaire: newer, draft: session.makeDraft())
        }
    }

    @Test func skipsEmptyAnswers() throws {
        var session = FormSession(questionnaire: try makeQuestionnaire(questions: """
            [{ "id": "comment",
               "type": "text",
               "text": "Comment" }]
            """))
        _ = session.setAnswer(.string(""), for: "comment")

        #expect(try session.makeResponse().answers.isEmpty)
    }

    @Test func includesSelectedOtherText() throws {
        var session = FormSession(questionnaire: try makeQuestionnaire(
            questions: """
                [{ "id": "pet",
                   "type": "singleChoice",
                   "choiceList": "pets",
                   "allowOther": true,
                   "text": "Pet" }]
                """,
            choiceLists: """
                [{ "id": "pets",
                   "choices": [{ "id": "cat",
                                 "text": "Cat" }] }]
                """
        ))
        _ = session.setAnswer(.string(ChoiceOptions.otherChoiceId), for: "pet")
        _ = session.setOtherText("Parrot", for: "pet")
        #expect(try session.makeResponse().answers.first?.otherText == "Parrot")

        _ = session.setAnswer(.string("cat"), for: "pet")
        #expect(try session.makeResponse().answers.first?.otherText == nil)
    }

    @Test(arguments: [
        ("en", "en"),
        ("fr", "uk"),
        (nil, "uk")
    ])
    func selectsLanguage(preferred: String?, expected: String) throws {
        let questionnaire = try makeQuestionnaire(questions: questions, language: "[\"uk\", \"en\"]")
        #expect(FormSession(questionnaire: questionnaire, language: preferred).language == expected)
    }
}
