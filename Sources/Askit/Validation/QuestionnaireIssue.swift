import Foundation

/// A problem found in a questionnaire by ``QuestionnaireValidator``.
public enum QuestionnaireIssue: Equatable, Sendable {

    /// The version is zero or negative.
    case invalidVersion(Int)
    /// The questionnaire has no sections.
    case noSections
    /// A section has no questions.
    case emptySection(sectionId: String)

    /// Two sections share the same id.
    case duplicateSectionId(String)
    /// Two questions share the same id.
    case duplicateQuestionId(String)
    /// Two choice lists share the same id.
    case duplicateChoiceListId(String)

    /// A choice list has no choices.
    case emptyChoiceList(listId: String)
    /// Two choices in one list share the same id.
    case duplicateChoiceId(String, listId: String)
    /// A choice uses the reserved id `other`.
    case reservedChoiceId(listId: String)

    /// A question refers to a choice list that does not exist.
    case unknownChoiceList(listId: String, questionId: String)
    /// A rating question has `min` greater than or equal to `max`.
    case invalidRatingScale(min: Int, max: Int, questionId: String)
    /// A validation rule has invalid minimum or maximum bounds.
    case invalidValidationRange(questionId: String)
    /// A validation rule does not fit the question type, such as `length` for a number.
    case invalidRuleForType(questionId: String)

    /// An empty `all` or `any` condition group.
    case emptyConditionGroup(owner: String)
    /// A condition refers to a question that does not exist.
    case conditionReferencesUnknownQuestion(String, owner: String)
    /// A question's condition refers to the question itself.
    case conditionReferencesItself(owner: String)
    /// A condition refers to a question that comes later.
    case conditionReferencesLaterQuestion(String, owner: String)
    /// A condition compares a question with a value of the wrong type or an unknown choice.
    case invalidConditionValue(String, owner: String)

    /// The list of languages contains the same code twice.
    case duplicateLanguage(String)
    /// The list of languages contains an empty code.
    case emptyLanguage
    /// Text has no translation for one of the questionnaire's languages.
    case missingTranslation(language: String, owner: String)

    /// A description of the issue.
    public var message: String {
        switch self {
        case .invalidVersion(let version):
            "Version must be greater than 0, got \(version)."

        case .noSections:
            "Questionnaire must have at least one section."

        case .emptySection(let sectionId):
            "Section '\(sectionId)' must have at least one question."

        case .duplicateSectionId(let id):
            "Duplicate section id '\(id)'."

        case .duplicateQuestionId(let id):
            "Duplicate question id '\(id)'."

        case .duplicateChoiceListId(let id):
            "Duplicate choice list id '\(id)'."

        case .emptyChoiceList(let listId):
            "Choice list '\(listId)' must have at least one choice."

        case .duplicateChoiceId(let id, let listId):
            "Duplicate choice id '\(id)' in list '\(listId)'."

        case .reservedChoiceId(let listId):
            "Choice id 'other' is reserved (list '\(listId)')."

        case let .unknownChoiceList(listId, questionId):
            "Question '\(questionId)' uses unknown choice list '\(listId)'."

        case let .invalidRatingScale(min, max, questionId):
            "Question '\(questionId)' has invalid rating scale \(min)...\(max)."

        case .invalidValidationRange(let questionId):
            "Question '\(questionId)' has a validator with invalid bounds."

        case .invalidRuleForType(let questionId):
            "Question '\(questionId)' has a validator that does not fit its type."

        case .emptyConditionGroup(let owner):
            "Condition of '\(owner)' has an empty all/any group."

        case let .conditionReferencesUnknownQuestion(id, owner):
            "Condition of '\(owner)' uses unknown question '\(id)'."

        case .conditionReferencesItself(let owner):
            "Condition of '\(owner)' refers to itself."

        case let .conditionReferencesLaterQuestion(id, owner):
            "Condition of '\(owner)' uses later question '\(id)'."

        case let .invalidConditionValue(id, owner):
            "Condition of '\(owner)' compares question '\(id)' with a value that does not fit it."

        case .duplicateLanguage(let language):
            "Language '\(language)' is listed more than once."

        case .emptyLanguage:
            "The list of languages contains an empty code."

        case let .missingTranslation(language, owner):
            "Text of '\(owner)' has no '\(language)' translation."
        }
    }
}
