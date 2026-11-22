import Foundation

public struct AnswerValidator {

    public static func validate(
        _ answer: AnswerValue,
        for question: Question,
        choices: [Choice] = []
    ) -> [AnswerIssue.Kind] {
        checkType(answer, question.type, choices) + question.validators.compactMap { check(answer, against: $0) }
    }

    private static func checkType(
        _ answer: AnswerValue,
        _ type: QuestionType,
        _ choices: [Choice]
    ) -> [AnswerIssue.Kind] {

        switch (type, answer) {
        case (.integer, .number(let value)):
            return value.rounded() == value ? [] : [.notInteger]

        case let (.rating(min, max), .number(value)):
            let isOnScale = value.rounded() == value && min <= max && (Double(min)...Double(max)).contains(value)
            return isOnScale ? [] : [.outOfRange]

        case (.date, .string(let value)):
            return isCalendarDate(value) ? [] : [.invalidDate]

        case let (.singleChoice(options), .string(id)):
            return allowedIds(choices, options).contains(id) ? [] : [.unknownChoice]

        case let (.multipleChoice(options), .list(ids)):
            return checkChoices(ids, choices, options)

        default:
            return []
        }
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
            ids.insert(FormSession.otherChoiceId)
        }
        return ids
    }

    private static func isCalendarDate(_ text: String) -> Bool {
        guard text.wholeMatch(of: /\d{4}-\d{2}-\d{2}/) != nil else {
            return false
        }

        let parts = text.split(separator: "-").compactMap { Int($0) }
        let calendar = Calendar(identifier: .gregorian)

        return DateComponents(year: parts[0], month: parts[1], day: parts[2]).isValidDate(in: calendar)
    }

    private static func check(_ answer: AnswerValue, against rule: ValidationRule) -> AnswerIssue.Kind? {
        switch (rule, answer) {
        case let (.range(min, max), .number(value)):
            return isOutside(value, min: min, max: max) ? .outOfRange : nil

        case let (.length(min, max), .string(value)):
            if let min, value.count < min { return .tooShort }
            if let max, value.count > max { return .tooLong }
            return nil

        case let (.format(format), .string(value)):
            return matches(value, format) ? nil : .invalidFormat

        case let (.selection(min, max), .list(ids)):
            return isOutside(ids.count, min: min, max: max) ? .wrongSelectionCount : nil

        default:
            return nil
        }
    }

    private static func isOutside<T: Comparable>(_ value: T, min: T?, max: T?) -> Bool {
        if let min, value < min { return true }
        if let max, value > max { return true }
        return false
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
