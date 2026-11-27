import Foundation

enum AnswerValidator {

    static func validate(_ answer: AnswerValue, for question: Question, choices: [Choice] = []) -> [AnswerIssue.Kind] {
        let typeIssues = checkType(answer, question.type, choices)

        let ruleIssues = question.validators.compactMap { rule in
            ruleIssue(answer, against: rule)
        }

        return typeIssues + ruleIssues
    }

    private static func checkType(
        _ answer: AnswerValue,
        _ type: QuestionType,
        _ choices: [Choice]
    ) -> [AnswerIssue.Kind] {

        switch (type, answer) {
        case (.integer, .number(let value)):
            if value.rounded() != value {
                return [.notInteger]
            }

        case (.rating(let min, let max), .number(let value)):
            if value.rounded() != value || value < Double(min) || value > Double(max) {
                return [.outOfRange]
            }

        case (.date, .string(let value)):
            if !AnswerValue.isCalendarDate(value) {
                return [.invalidDate]
            }

        case (.singleChoice(let options), .string(let id)):
            if !allowedIds(choices, options).contains(id) {
                return [.unknownChoice]
            }

        case (.multipleChoice(let options), .list(let ids)):
            return checkChoices(ids, choices, options)

        default:
            break
        }

        return []
    }

    private static func checkChoices(
        _ ids: [String],
        _ choices: [Choice],
        _ options: ChoiceOptions
    ) -> [AnswerIssue.Kind] {

        var issues: [AnswerIssue.Kind] = []

        if !Set(ids).isSubset(of: allowedIds(choices, options)) {
            issues.append(.unknownChoice)
        }

        let exclusiveIds = Set(choices.filter(\.isExclusive).map(\.id))
        if ids.count > 1, ids.contains(where: exclusiveIds.contains) {
            issues.append(.invalidCombination)
        }

        return issues
    }

    private static func allowedIds(_ choices: [Choice], _ options: ChoiceOptions) -> Set<String> {
        var ids = Set(choices.map(\.id))
        if options.allowOther {
            ids.insert(ChoiceOptions.otherChoiceId)
        }
        return ids
    }

    private static func ruleIssue(_ answer: AnswerValue, against rule: ValidationRule) -> AnswerIssue.Kind? {
        switch (rule, answer) {
        case let (.range(min, max), .number(value)):
            return isOutOfBounds(value, min: min, max: max) ? .outOfRange : nil

        case let (.length(min, max), .string(value)):
            if let min, value.count < min { return .tooShort }
            if let max, value.count > max { return .tooLong }
            return nil

        case let (.format(format), .string(value)):
            return matches(value, format) ? nil : .invalidFormat

        case let (.selection(min, max), .list(ids)):
            return isOutOfBounds(ids.count, min: min, max: max) ? .wrongSelectionCount : nil

        default:
            return nil
        }
    }

    private static func isOutOfBounds<T: Comparable>(_ value: T, min: T?, max: T?) -> Bool {
        if let min, value < min { return true }
        if let max, value > max { return true }
        return false
    }

    private static func matches(_ text: String, _ format: ValidationRule.TextFormat) -> Bool {
        switch format {
        case .email:
            return text.range(of: #"^[^@\s]+@[^@\s]+\.[^@\s]+$"#, options: .regularExpression) != nil

        case .phone:
            let normalizedPhone = text.filter { !" -()".contains($0) }
            return normalizedPhone.range(of: #"^\+\d{7,15}$"#, options: .regularExpression) != nil
        }
    }
}
