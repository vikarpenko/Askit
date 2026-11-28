import Testing
@testable import Askit

@Suite("QuestionnaireValidator")
struct QuestionnaireValidatorTests {

    @Test func acceptsValidQuestionnaire() throws {
        let questionnaire = try makeQuestionnaire(
            questions: """
                [
                  { "id": "hasPet",
                    "type": "boolean",
                    "text": "Do you have a pet?" },

                  { "id": "pet",
                    "type": "singleChoice",
                    "choiceList": "pets",
                    "text": "Which one?",
                    "showIf": { "question": "hasPet",
                                "operator": "equals",
                                "value": true } }
                ]
                """,
            choiceLists: """
                [{ "id": "pets",
                   "choices": [{ "id": "cat",
                                 "text": "Cat" }] }]
                """
        )
        #expect(QuestionnaireValidator.validate(questionnaire).isEmpty)
    }

    @Test func detectsDuplicateQuestionId() throws {
        let questionnaire = try makeQuestionnaire(questions: """
            [
              { "id": "name", "type": "text", "text": "Name" },
              { "id": "name", "type": "text", "text": "Name again" }
            ]
            """)
        #expect(QuestionnaireValidator.validate(questionnaire) == [.duplicateQuestionId("name")])
    }

    @Test func detectsUnknownChoiceList() throws {
        let questionnaire = try makeQuestionnaire(questions: """
            [{ "id": "pet", "type": "singleChoice", "choiceList": "missing", "text": "Pet" }]
            """)
        #expect(QuestionnaireValidator.validate(questionnaire) == [
            .unknownChoiceList(listId: "missing", questionId: "pet")
        ])
    }

    @Test func detectsUnknownQuestionReference() throws {
        let questionnaire = try makeQuestionnaire(questions: """
            [{ "id": "name", "type": "text", "text": "Name",
               "showIf": { "question": "missing", "operator": "isAnswered" } }]
            """)
        #expect(QuestionnaireValidator.validate(questionnaire) == [
            .conditionReferencesUnknownQuestion("missing", owner: "name")
        ])
    }

    @Test func detectsLaterQuestionReference() throws {
        let questionnaire = try makeQuestionnaire(questions: """
            [
              { "id": "name",
                "type": "text",
                "text": "Name",
                "showIf": { "question": "age", "operator": "isAnswered" } },

              { "id": "age", "type": "integer", "text": "Age" }
            ]
            """)
        #expect(QuestionnaireValidator.validate(questionnaire) == [
            .conditionReferencesLaterQuestion("age", owner: "name")
        ])
    }

    @Test func detectsMissingTranslation() throws {
        let questionnaire = try makeQuestionnaire(
            questions: """
                        [{ "id": "name", "type": "text", "text": { "uk": "Імʼя" } }]
                       """,
            language: "[\"uk\", \"en\"]"
        )
        #expect(QuestionnaireValidator.validate(questionnaire) == [
            .missingTranslation(language: "en", owner: "name")
        ])
    }

    @Test func detectsDuplicateLanguage() throws {
        let questionnaire = try makeQuestionnaire(
            questions: """
                        [{ "id": "name", "type": "text", "text": "Name" }]
                       """,
            language: "[\"uk\", \"uk\"]"
        )
        #expect(QuestionnaireValidator.validate(questionnaire) == [.duplicateLanguage("uk")])
    }
}
