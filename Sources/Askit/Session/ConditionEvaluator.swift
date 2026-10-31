import Foundation

public enum ConditionEvaluator {

    public static func evaluate(_ condition: Condition, answers: [String: AnswerValue]) -> Bool {
        guard let answer = answers[condition.question], !answer.isEmpty else {
            return false
        }

        switch condition.operation {
        case .isAnswered:
            return true

        case .equals:
            return answer == condition.value

        case .notEquals:
            return answer != condition.value

        case .lessThan:
            guard let value = condition.value else { return false }
            return isLess(answer, than: value)

        case .greaterThan:
            guard let value = condition.value else { return false }
            return isLess(value, than: answer)

        case .contains:
            guard case .list(let items) = answer, case .string(let item) = condition.value else { return false }
            return items.contains(item)
        }
    }

    private static func isLess(_ lhs: AnswerValue, than rhs: AnswerValue) -> Bool {
        switch (lhs, rhs) {
        case let (.number(left), .number(right)): left < right
        case let (.string(left), .string(right)): left < right
        default: false
        }
    }

}
