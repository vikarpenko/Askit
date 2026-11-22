import Foundation

public enum ConditionEvaluator {

    public static func evaluate(_ condition: Condition, answers: [String: AnswerValue]) -> Bool {
        switch condition {
        case .comparison(let comparison):
            evaluate(comparison, answers: answers)

        case .all(let conditions):
            conditions.allSatisfy { evaluate($0, answers: answers) }

        case .any(let conditions):
            conditions.contains { evaluate($0, answers: answers) }
        }
    }

    private static func evaluate(_ comparison: Comparison, answers: [String: AnswerValue]) -> Bool {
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

    private static func compare(_ answer: AnswerValue, _ operation: ComparisonOperator, _ value: AnswerValue) -> Bool {
        switch operation {
        case .equals: isEqual(answer, value)
        case .notEquals: !isEqual(answer, value)
        case .lessThan: isLess(answer, than: value)
        case .greaterThan: isLess(value, than: answer)
        case .contains: contains(answer, value)
        case .isAnswered: true
        case .unknown: false
        }
    }

    private static func isLess(_ lhs: AnswerValue, than rhs: AnswerValue) -> Bool {
        switch (lhs, rhs) {
        case let (.number(left), .number(right)): left < right
        case let (.string(left), .string(right)): left < right
        default: false
        }
    }

    private static func isEqual(_ lhs: AnswerValue, _ rhs: AnswerValue) -> Bool {
        if case .list(let left) = lhs, case .list(let right) = rhs {
            return Set(left) == Set(right)
        }
        return lhs == rhs
    }

    private static func contains(_ answer: AnswerValue, _ value: AnswerValue) -> Bool {
        if case .list(let items) = answer, case .string(let item) = value {
            return items.contains(item)
        }
        return false
    }
}
