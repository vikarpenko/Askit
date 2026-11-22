import Foundation

public enum QuestionnaireValidator {

    public static func validate(_ questionnaire: Questionnaire) -> [QuestionnaireIssue] {
        checkStructure(questionnaire)
        + checkUniqueIds(questionnaire)
        + checkChoiceLists(questionnaire)
        + checkQuestions(questionnaire)
        + checkConditions(questionnaire)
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
            if list.choices.isEmpty {
                issues.append(.emptyChoiceList(listId: list.id))
            }

            for id in duplicates(in: list.choices.map(\.id)) {
                issues.append(.duplicateChoiceId(id, listId: list.id))
            }

            if list.choices.contains(where: { $0.id == "other" }) {
                issues.append(.reservedChoiceId(listId: list.id))
            }
        }

        return issues
    }

    private static func checkQuestions(_ questionnaire: Questionnaire) -> [QuestionnaireIssue] {
        var issues: [QuestionnaireIssue] = []
        let listIds = Set(questionnaire.choiceLists.map(\.id))

        for question in questionnaire.sections.flatMap(\.questions) {
            switch question.type {
            case .singleChoice(let options), .multipleChoice(let options):
                if !listIds.contains(options.choiceListId) {
                    issues.append(.unknownChoiceList(listId: options.choiceListId, questionId: question.id))
                }

            case let .rating(min, max):
                if min >= max {
                    issues.append(.invalidRatingScale(min: min, max: max, questionId: question.id))
                }

            default:
                break
            }

            if question.validators.contains(where: hasInvalidRange) {
                issues.append(.invalidValidationRange(questionId: question.id))
            }
        }

        return issues
    }

    private static func hasInvalidRange(_ rule: ValidationRule) -> Bool {
        switch rule {
        case let .range(min?, max?): min > max
        case let .length(min?, max?), let .selection(min?, max?): min > max
        default: false
        }
    }

    private static func checkConditions(_ questionnaire: Questionnaire) -> [QuestionnaireIssue] {
        let questionIds = questionnaire.sections.flatMap(\.questions).map(\.id)
        let positions = Dictionary(questionIds.enumerated().map { ($1, $0) }) { first, _ in first }

        var issues: [QuestionnaireIssue] = []
        var position = 0

        for section in questionnaire.sections {
            if let condition = section.showIf {
                issues += check(condition, owner: section.id, position: position, positions: positions)
            }

            for question in section.questions {
                if let condition = question.showIf {
                    issues += check(condition, owner: question.id, position: position, positions: positions)
                }
                position += 1
            }
        }

        return issues
    }

    private static func check(
        _ condition: Condition,
        owner: String,
        position: Int,
        positions: [String: Int]
    ) -> [QuestionnaireIssue] {

        switch condition {
        case .all(let conditions), .any(let conditions):
            if conditions.isEmpty {
                return [.emptyConditionGroup(owner: owner)]
            }
            return conditions.flatMap { check($0, owner: owner, position: position, positions: positions) }

        case .comparison(let comparison):
            let id = comparison.questionId

            guard let referenced = positions[id] else {
                return [.conditionReferencesUnknownQuestion(id, owner: owner)]
            }
            if referenced == position, id == owner {
                return [.conditionReferencesItself(owner: owner)]
            }
            if referenced >= position {
                return [.conditionReferencesLaterQuestion(id, owner: owner)]
            }
            return []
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
