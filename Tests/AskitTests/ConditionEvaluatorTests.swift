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

    func compare(_ questionId: String, _ operation: Comparison.Operator, _ value: AnswerValue? = nil) -> Condition {
        return .comparison(Comparison(questionId: questionId, operation: operation, value: value))
    }

    @Test(arguments: [
        (Comparison.Operator.equals, AnswerValue.number(30), true),
        (.equals, .number(31), false),
        (.notEquals, .number(31), true),
        (.lessThan, .number(40), true),
        (.lessThan, .number(30), false),
        (.greaterThan, .number(18), true),
        (.greaterThan, .string("18"), false)
    ])
    func comparesNumbers(operation: Comparison.Operator, value: AnswerValue, expected: Bool) {
        #expect(ConditionEvaluator.isSatisfied(compare("age", operation, value), answers: answers) == expected)
    }

    @Test func containsListItem() {
        #expect(ConditionEvaluator.isSatisfied(compare("hobbies", .contains, .string("music")), answers: answers))
        #expect(!ConditionEvaluator.isSatisfied(compare("hobbies", .contains, .string("chess")), answers: answers))
    }

    @Test func listEqualityIgnoresOrder() {
        let condition = compare("hobbies", .equals, .list(["sport", "music"]))
        #expect(ConditionEvaluator.isSatisfied(condition, answers: answers))
    }

    @Test func requiresNonEmptyAnswer() {
        #expect(ConditionEvaluator.isSatisfied(compare("name", .isAnswered), answers: answers))
        #expect(!ConditionEvaluator.isSatisfied(compare("empty", .isAnswered), answers: answers))
        #expect(!ConditionEvaluator.isSatisfied(compare("missing", .isAnswered), answers: answers))
    }

    @Test func notEqualsRequiresAnswer() {
        #expect(!ConditionEvaluator.isSatisfied(compare("missing", .notEquals, .number(1)), answers: answers))
    }

    @Test func evaluatesGroups() {
        let adult = compare("age", .greaterThan, .number(18))
        let bob = compare("name", .equals, .string("Bob"))

        #expect(!ConditionEvaluator.isSatisfied(.all([adult, bob]), answers: answers))
        #expect(ConditionEvaluator.isSatisfied(.any([adult, bob]), answers: answers))
        #expect(ConditionEvaluator.isSatisfied(.all([]), answers: answers))
        #expect(!ConditionEvaluator.isSatisfied(.any([]), answers: answers))
    }
}
