import Foundation

public enum QuestionnaireIssue: Equatable, Sendable {
    case invalidVersion(Int)
    case noSections
    case duplicateSectionId(String)
    case duplicateQuestionId(String)
    case duplicateChoiceListId(String)
    case duplicateChoiceId(String, listId: String)
    case emptySection(sectionId: String)
    case emptyChoiceList(listId: String)
    case emptyConditionGroup(owner: String)
    case reservedChoiceId(listId: String)
    case unknownChoiceList(listId: String, questionId: String)
    case invalidRatingScale(min: Int, max: Int, questionId: String)
    case invalidValidationRange(questionId: String)
    case conditionReferencesUnknownQuestion(String, owner: String)
    case conditionReferencesItself(owner: String)
    case conditionReferencesLaterQuestion(String, owner: String)

    public var message: String {
        switch self {
        case .invalidVersion(let version):
            "Version must be greater than 0, got \(version)."

        case .noSections:
            "Questionnaire must have at least one section."

        case .duplicateSectionId(let id):
            "Duplicate section id '\(id)'."

        case .duplicateQuestionId(let id):
            "Duplicate question id '\(id)'."

        case .duplicateChoiceListId(let id):
            "Duplicate choice list id '\(id)'."

        case .duplicateChoiceId(let id, let listId):
            "Duplicate choice id '\(id)' in list '\(listId)'."

        case .emptySection(let sectionId):
            "Section '\(sectionId)' must have at least one question."

        case .emptyChoiceList(let listId):
            "Choice list '\(listId)' must have at least one choice."

        case .emptyConditionGroup(let owner):
            "Condition of '\(owner)' has an empty all/any group."

        case .reservedChoiceId(let listId):
            "Choice id 'other' is reserved (list '\(listId)')."

        case let .unknownChoiceList(listId, questionId):
            "Question '\(questionId)' uses unknown choice list '\(listId)'."

        case let .invalidRatingScale(min, max, questionId):
            "Question '\(questionId)' has invalid rating scale \(min)...\(max)."

        case .invalidValidationRange(let questionId):
            "Question '\(questionId)' has a validator with min greater than max."

        case let .conditionReferencesUnknownQuestion(id, owner):
            "Condition of '\(owner)' uses unknown question '\(id)'."

        case .conditionReferencesItself(let owner):
            "Condition of '\(owner)' refers to itself."

        case let .conditionReferencesLaterQuestion(id, owner):
            "Condition of '\(owner)' uses later question '\(id)'."
        }
    }
}
