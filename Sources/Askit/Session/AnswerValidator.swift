import Foundation

public struct AnswerValidator {

    public static func validate(_ answer: AnswerValue, for question: Question) -> [AnswerIssue.Kind] {
        question.validators.compactMap { check(answer, against: $0) }
    }

    private static func check(_ answer: AnswerValue, against rule: ValidationRule) -> AnswerIssue.Kind? {
        switch (rule, answer) {
        case let (.range(min, max), .number(value)):
            if let min, value < min { return .outOfRange }
            if let max, value > max { return .outOfRange }
            return nil

        case let (.length(min, max), .string(value)):
            if let min, value.count < min { return .tooShort }
            if let max, value.count > max { return .tooLong }
            return nil

        case let (.format(format), .string(value)):
            return matches(value, format) ? nil : .invalidFormat

        case let (.selection(min, max), .list(ids)):
            if let min, ids.count < min { return .wrongSelectionCount }
            if let max, ids.count > max { return .wrongSelectionCount }
            return nil

        default:
            return nil
        }
    }

    private static func matches(_ text: String, _ format: ValidationRule.TextFormat) -> Bool {
        switch format {
        case .email:
            return text.range(of: #"^[^@\s]+@[^@\s]+\.[^@\s]+$"#, options: .regularExpression) != nil

        case .phone:
            let compact = text.filter { !" -()".contains($0) }
            return compact.range(of: #"^\+\d{7,15}$"#, options: .regularExpression) != nil

        case .unknown:
            return true
        }
    }

}
