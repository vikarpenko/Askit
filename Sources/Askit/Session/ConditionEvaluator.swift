import Foundation

enum ConditionEvaluator {

    static func isSatisfied(_ condition: Condition, answers: [String: AnswerValue]) -> Bool {
        switch condition {
        case .comparison(let comparison):
            isSatisfied(comparison, answers: answers)

        case .all(let conditions):
            conditions.allSatisfy { isSatisfied($0, answers: answers) }

        case .any(let conditions):
            conditions.contains { isSatisfied($0, answers: answers) }
        }
    }

    private static func isSatisfied(_ comparison: Comparison, answers: [String: AnswerValue]) -> Bool {
        guard let answer = answers[comparison.questionId], !answer.isEmpty else {
            return false
        }

        if comparison.operation == .isAnswered {
            return true
        }

        guard let value = comparison.value else {
            return false
        }

        return compare(answer, comparison.operation, value)
    }

    private static func compare(
        _ answer: AnswerValue,
        _ operation: Comparison.Operator,
        _ value: AnswerValue
    ) -> Bool {

        switch operation {
        case .equals: isEqual(answer, value)
        case .notEquals: !isEqual(answer, value)
        case .lessThan: isLess(answer, than: value)
        case .greaterThan: isLess(value, than: answer)
        case .contains: contains(answer, value)
        case .isAnswered: true
        }
    }

    private static func isLess(_ answer: AnswerValue, than value: AnswerValue) -> Bool {
        switch (answer, value) {
        case let (.number(left), .number(right)): left < right
        case let (.string(left), .string(right)): left < right
        default: false
        }
    }

    private static func isEqual(_ answer: AnswerValue, _ value: AnswerValue) -> Bool {
        if case .list(let left) = answer, case .list(let right) = value {
            return Set(left) == Set(right)
        }
        return answer == value
    }

    private static func contains(_ answer: AnswerValue, _ value: AnswerValue) -> Bool {
        if case .list(let items) = answer, case .string(let item) = value {
            return items.contains(item)
        }
        return false
    }
}
