import Testing
@testable import Askit

@Suite("ConditionEvaluator")
struct ConditionEvaluatorTests {

    let answers: [String: AnswerValue] = [
        "age": .number(30),
        "name": .string("Anna"),
        "hobbies": .list(["music", "sport"]),
        "empty": .string("")
    ]

    func compare(_ questionId: String, _ operation: ComparisonOperator, _ value: AnswerValue? = nil) -> Condition {
        return .comparison(Comparison(questionId: questionId, operation: operation, value: value))
    }

    @Test(arguments: [
        (ComparisonOperator.equals, AnswerValue.number(30), true),
        (.equals, .number(31), false),
        (.notEquals, .number(31), true),
        (.lessThan, .number(40), true),
        (.lessThan, .number(30), false),
        (.greaterThan, .number(18), true),
        (.greaterThan, .string("18"), false)
    ])
    func comparesNumbers(operation: ComparisonOperator, value: AnswerValue, expected: Bool) {
        #expect(ConditionEvaluator.evaluate(compare("age", operation, value), answers: answers) == expected)
    }

    @Test func containsChecksListItems() {
        #expect(ConditionEvaluator.evaluate(compare("hobbies", .contains, .string("music")), answers: answers))
        #expect(!ConditionEvaluator.evaluate(compare("hobbies", .contains, .string("chess")), answers: answers))
    }

    @Test func listEqualityIgnoresOrder() {
        let condition = compare("hobbies", .equals, .list(["sport", "music"]))
        #expect(ConditionEvaluator.evaluate(condition, answers: answers))
    }

    @Test func isAnsweredNeedsNonEmptyAnswer() {
        #expect(ConditionEvaluator.evaluate(compare("name", .isAnswered), answers: answers))
        #expect(!ConditionEvaluator.evaluate(compare("empty", .isAnswered), answers: answers))
        #expect(!ConditionEvaluator.evaluate(compare("missing", .isAnswered), answers: answers))
    }

    @Test func missingAnswerIsNeverTrue() {
        #expect(!ConditionEvaluator.evaluate(compare("missing", .notEquals, .number(1)), answers: answers))
    }

    @Test func unknownOperatorIsFalse() {
        #expect(!ConditionEvaluator.evaluate(compare("age", .unknown, .number(30)), answers: answers))
    }

    @Test func allAndAnyGroups() {
        let adult = compare("age", .greaterThan, .number(18))
        let bob = compare("name", .equals, .string("Bob"))

        #expect(!ConditionEvaluator.evaluate(.all([adult, bob]), answers: answers))
        #expect(ConditionEvaluator.evaluate(.any([adult, bob]), answers: answers))
        #expect(ConditionEvaluator.evaluate(.all([]), answers: answers))
        #expect(!ConditionEvaluator.evaluate(.any([]), answers: answers))
    }
}
