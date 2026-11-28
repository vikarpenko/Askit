import Testing
@testable import Askit

@Suite("AnswerValidator")
struct AnswerValidatorTests {

    func question(_ json: String) throws -> Question {
        let questionnaire = try makeQuestionnaire(questions: "[\(json)]")
        return try #require(questionnaire.sections.first?.questions.first)
    }

    @Test(arguments: [
        (AnswerValue.number(17), [AnswerIssue.Kind.outOfRange]),
        (.number(18), []),
        (.number(99), []),
        (.number(100), [.outOfRange])
    ])
    func rangeValidation(answer: AnswerValue, expected: [AnswerIssue.Kind]) throws {
        let question = try question("""
            { "id": "age",
              "type": "decimal",
              "text": "Age",
              "validators": [{
                  "type": "range",
                  "min": 18,
                  "max": 99
              }] }
            """)
        #expect(AnswerValidator.validate(answer, for: question) == expected)
    }

    @Test(arguments: [
        ("a", [AnswerIssue.Kind.tooShort]),
        ("abc", []),
        ("abcdef", [.tooLong])
    ])
    func lengthValidation(text: String, expected: [AnswerIssue.Kind]) throws {
        let question = try question("""
            { "id": "nick",
              "type": "text",
              "text": "Nickname",
              "validators": [{
                  "type": "length",
                  "min": 2,
                  "max": 5
              }] }
            """)
        #expect(AnswerValidator.validate(.string(text), for: question) == expected)
    }

    @Test(arguments: [
        ("anna@mail.com", true),
        ("anna@mail", false),
        ("anna mail.com", false)
    ])
    func emailValidation(email: String, isValid: Bool) throws {
        let question = try question("""
            { "id": "email",
              "type": "text",
              "text": "Email",
              "validators": [{
                   "type": "format",
                   "format": "email"
              }] }
            """)
        #expect(AnswerValidator.validate(.string(email), for: question).isEmpty == isValid)
    }

    @Test(arguments: [
        (AnswerValue.number(3), [AnswerIssue.Kind]()),
        (.number(0), [.outOfRange]),
        (.number(6), [.outOfRange]),
        (.number(2.5), [.outOfRange])
    ])
    func ratingValidation(answer: AnswerValue, expected: [AnswerIssue.Kind]) throws {
        let question = try question("""
            { "id": "score",
              "type": "rating",
              "text": "Score",
              "min": 1,
              "max": 5 }
            """)
        #expect(AnswerValidator.validate(answer, for: question) == expected)
    }

    let choices = [
        Choice(id: "music", text: .single("Music"), isExclusive: false),
        Choice(id: "sport", text: .single("Sport"), isExclusive: false),
        Choice(id: "none", text: .single("Nothing"), isExclusive: true)
    ]

    @Test(arguments: [
        (["music", "sport"], [AnswerIssue.Kind]()),
        (["none"], []),
        (["music", "none"], [.invalidCombination]),
        (["chess"], [.unknownChoice]),
        (["other"], [])
    ])
    func multipleChoiceValidation(ids: [String], expected: [AnswerIssue.Kind]) throws {
        let question = try question("""
            { "id": "hobbies",
              "type": "multipleChoice",
              "text": "Hobbies",
              "choiceList": "hobbies",
              "allowOther": true }
            """)
        #expect(AnswerValidator.validate(.list(ids), for: question, choices: choices) == expected)
    }

    @Test func disallowedOtherChoice() throws {
        let question = try question("""
            { "id": "hobby",
              "type": "singleChoice",
              "text": "Hobby",
              "choiceList": "hobbies" }
            """)
        #expect(AnswerValidator.validate(.string("other"), for: question, choices: choices) == [.unknownChoice])
    }
}
