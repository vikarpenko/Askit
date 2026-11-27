import Foundation

/// Checks a questionnaire for mistakes before it is shown to the user.
///
/// ``AskitService`` runs it on every questionnaire loaded from the server and rejects invalid ones.
public enum QuestionnaireValidator {

    /// Finds problems such as duplicate ids, unknown choice lists, broken conditions or missing translations.
    ///
    /// - Parameter questionnaire: The questionnaire to check.
    /// - Returns: All found issues, or an empty array if the questionnaire is valid.
    public static func validate(_ questionnaire: Questionnaire) -> [QuestionnaireIssue] {
        checkStructure(questionnaire)
        + checkUniqueIds(questionnaire)
        + checkChoiceLists(questionnaire)
        + checkQuestions(questionnaire)
        + checkConditions(questionnaire)
        + checkLanguages(questionnaire)
        + checkTranslations(questionnaire)
    }

    private static func checkStructure(_ questionnaire: Questionnaire) -> [QuestionnaireIssue] {
        var issues: [QuestionnaireIssue] = []

        if questionnaire.version <= 0 {
            issues.append(.invalidVersion(questionnaire.version))
        }

        if questionnaire.sections.isEmpty {
            issues.append(.noSections)
        }

        for section in questionnaire.sections where section.questions.isEmpty {
            issues.append(.emptySection(sectionId: section.id))
        }

        return issues
    }

    private static func checkUniqueIds(_ questionnaire: Questionnaire) -> [QuestionnaireIssue] {
        var issues: [QuestionnaireIssue] = []

        let sectionIds = questionnaire.sections.map(\.id)
        let questionIds = questionnaire.sections.flatMap(\.questions).map(\.id)

        for id in duplicates(in: sectionIds) {
            issues.append(.duplicateSectionId(id))
        }

        for id in duplicates(in: questionIds) {
            issues.append(.duplicateQuestionId(id))
        }

        for id in duplicates(in: questionnaire.choiceLists.map(\.id)) {
            issues.append(.duplicateChoiceListId(id))
        }

        return issues
    }

    private static func checkChoiceLists(_ questionnaire: Questionnaire) -> [QuestionnaireIssue] {
        var issues: [QuestionnaireIssue] = []

        for list in questionnaire.choiceLists {
            let choiceIds = list.choices.map(\.id)

            if choiceIds.isEmpty {
                issues.append(.emptyChoiceList(listId: list.id))
            }

            for id in duplicates(in: choiceIds) {
                issues.append(.duplicateChoiceId(id, listId: list.id))
            }

            if choiceIds.contains(ChoiceOptions.otherChoiceId) {
                issues.append(.reservedChoiceId(listId: list.id))
            }
        }

        return issues
    }

    private static func checkQuestions(_ questionnaire: Questionnaire) -> [QuestionnaireIssue] {
        var issues: [QuestionnaireIssue] = []
        let listIds = Set(questionnaire.choiceLists.map(\.id))

        for section in questionnaire.sections {
            for question in section.questions {

                if let options = question.type.choiceOptions, !listIds.contains(options.choiceListId) {
                    issues.append(.unknownChoiceList(listId: options.choiceListId, questionId: question.id))
                }

                if case let .rating(min, max) = question.type, min >= max {
                    issues.append(.invalidRatingScale(min: min, max: max, questionId: question.id))
                }

                if question.validators.contains(where: { hasInvalidBounds($0) }) {
                    issues.append(.invalidValidationRange(questionId: question.id))
                }

                if question.validators.contains(where: { !canApply($0, to: question.type) }) {
                    issues.append(.invalidRuleForType(questionId: question.id))
                }
            }
        }

        return issues
    }

    private static func canApply(_ rule: ValidationRule, to type: QuestionType) -> Bool {
        switch (rule, type) {
        case (.range, .integer), (.range, .decimal),
             (.length, .text), (.format, .text),
             (.selection, .multipleChoice): true
        default: false
        }
    }

    private static func hasInvalidBounds(_ rule: ValidationRule) -> Bool {
        switch rule {
        case let .range(min?, max?):
            return min > max

        case let .length(min, max), let .selection(min, max):
            if let min, min < 0 { return true }
            if let max, max < 0 { return true }
            if let min, let max { return min > max }
            return false

        default:
            return false
        }
    }

    private static func duplicates(in ids: [String]) -> [String] {
        var seen = Set<String>()
        var duplicated = Set<String>()

        for id in ids where !seen.insert(id).inserted {
            duplicated.insert(id)
        }

        return duplicated.sorted()
    }
}

private extension QuestionnaireValidator {

    private static func checkConditions(_ questionnaire: Questionnaire) -> [QuestionnaireIssue] {
        let questions = questionnaire.sections.flatMap(\.questions)
        var positions: [String: Int] = [:]

        for (index, question) in questions.enumerated() where positions[question.id] == nil {
            positions[question.id] = index
        }

        var issues: [QuestionnaireIssue] = []
        var position = 0

        for section in questionnaire.sections {
            if let condition = section.showIf {
                issues += check(
                    condition: condition,
                    owner: section.id,
                    position: position,
                    positions: positions,
                    in: questionnaire
                )
            }

            for question in section.questions {
                if let condition = question.showIf {
                    issues += check(
                        condition: condition,
                        owner: question.id,
                        position: position,
                        positions: positions,
                        in: questionnaire
                    )
                }
                position += 1
            }
        }

        return issues
    }

    private static func check(
        condition: Condition,
        owner: String,
        position: Int,
        positions: [String: Int],
        in questionnaire: Questionnaire
    ) -> [QuestionnaireIssue] {

        switch condition {
        case .all(let conditions), .any(let conditions):
            guard !conditions.isEmpty else {
                return [.emptyConditionGroup(owner: owner)]
            }

            return conditions.flatMap {
                check(
                    condition: $0,
                    owner: owner,
                    position: position,
                    positions: positions,
                    in: questionnaire
                )
            }

        case .comparison(let comparison):
            let id = comparison.questionId

            guard let referencedPosition = positions[id] else {
                return [.conditionReferencesUnknownQuestion(id, owner: owner)]
            }

            if referencedPosition == position, id == owner {
                return [.conditionReferencesItself(owner: owner)]
            }

            if referencedPosition >= position {
                return [.conditionReferencesLaterQuestion(id, owner: owner)]
            }

            if !isValidComparison(comparison, in: questionnaire) {
                return [.invalidConditionValue(id, owner: owner)]
            }

            return []
        }
    }

    private static func isValidComparison(_ comparison: Comparison, in questionnaire: Questionnaire) -> Bool {
        if comparison.operation == .isAnswered {
            return true
        }

        let questions = questionnaire.sections.flatMap(\.questions)
        guard let value = comparison.value,
              let question = questions.first(where: { $0.id == comparison.questionId }) else {
            return false
        }

        var choiceIds = Set(questionnaire.choices(for: question).map(\.id))
        if question.type.choiceOptions?.allowOther == true {
            choiceIds.insert(ChoiceOptions.otherChoiceId)
        }

        switch (question.type, comparison.operation, value) {
        case (.boolean, .equals, .bool),
             (.boolean, .notEquals, .bool),
             (.text, .equals, .string),
             (.text, .notEquals, .string):
            return true

        case (.integer, _, .number),
             (.decimal, _, .number),
             (.rating, _, .number):
            return comparison.operation != .contains

        case (.date, _, .string(let date)):
            return comparison.operation != .contains && AnswerValue.isCalendarDate(date)

        case (.singleChoice, .equals, .string(let id)),
             (.singleChoice, .notEquals, .string(let id)),
             (.multipleChoice, .contains, .string(let id)):
            return choiceIds.contains(id)

        case (.multipleChoice, .equals, .list(let ids)),
             (.multipleChoice, .notEquals, .list(let ids)):
            return Set(ids).isSubset(of: choiceIds)

        default:
            return false
        }
    }
}

private extension QuestionnaireValidator {

    private static func checkLanguages(_ questionnaire: Questionnaire) -> [QuestionnaireIssue] {
        var issues: [QuestionnaireIssue] = []

        for language in duplicates(in: questionnaire.languages) {
            issues.append(.duplicateLanguage(language))
        }

        if questionnaire.languages.contains(where: \.isEmpty) {
            issues.append(.emptyLanguage)
        }

        return issues
    }

    private static func checkTranslations(_ questionnaire: Questionnaire) -> [QuestionnaireIssue] {
        var texts: [(owner: String, text: LocalizedText?)] = [
            (questionnaire.id, questionnaire.title),
            (questionnaire.id, questionnaire.description)
        ]

        for section in questionnaire.sections {
            texts += [
                (section.id, section.title),
                (section.id, section.description)
            ]

            for question in section.questions {
                texts += [
                    (question.id, question.text),
                    (question.id, question.hint)
                ]
            }
        }

        for list in questionnaire.choiceLists {
            texts += list.choices.map { ("\(list.id).\($0.id)", $0.text) }
        }

        var issues: [QuestionnaireIssue] = []

        for (owner, text) in texts {
            guard case .localized(let translations)? = text else {
                continue
            }

            for language in questionnaire.languages where translations[language] == nil {
                issues.append(.missingTranslation(language: language, owner: owner))
            }
        }

        return issues
    }
}
