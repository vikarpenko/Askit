import Foundation

public enum ConditionEvaluator {

    public static func evaluate(_ condition: Condition, answers: [String: AnswerValue]) -> Bool {
        guard let answer = answers[condition.question] else {
            return false
        }

        switch condition.operation {
        case .isAnswered:
            return true

        case .equals:
            return isEqual(answer, condition.value)

        case .notEquals:
            return !isEqual(answer, condition.value)

        case .lessThan:
            guard let lhs = answer.number, let rhs = condition.value?.number else { return false }
            return lhs < rhs

        case .greaterThan:
            guard let lhs = answer.number, let rhs = condition.value?.number else { return false }
            return lhs > rhs

        case .contains:
            guard case .list(let items) = answer, case .string(let item) = condition.value else { return false }
            return items.contains(item)
        }
    }

    private static func isEqual(_ answer: AnswerValue, _ value: AnswerValue?) -> Bool {
        if let lhs = answer.number, let rhs = value?.number {
            return lhs == rhs
        }
        return answer == value
    }
}

private extension AnswerValue {
    var number: Double? {
        switch self {
        case .int(let value): Double(value)
        case .double(let value): value
        default: nil
        }
    }
}
