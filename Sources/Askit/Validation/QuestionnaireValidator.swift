import Foundation

public enum QuestionnaireValidator {

    public static func validate(_ questionnaire: Questionnaire) -> [QuestionnaireIssue] {
        checkStructure(questionnaire)
        + checkUniqueIds(questionnaire)
        + checkChoiceLists(questionnaire)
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

    private static func duplicates(in ids: [String]) -> [String] {
        var seen = Set<String>()
        var duplicated = Set<String>()

        for id in ids where !seen.insert(id).inserted {
            duplicated.insert(id)
        }

        return duplicated.sorted()
    }

}
