import Foundation

public enum QuestionnaireIssue: Equatable, Sendable {
    case invalidVersion(Int)
    case noSections
    case emptySection(sectionId: String)
    case duplicateSectionId(String)
    case duplicateQuestionId(String)
    case emptyChoiceList(listId: String)
    case duplicateChoiceId(String, listId: String)
    case reservedChoiceId(listId: String)

    public var message: String {
        switch self {
        case .invalidVersion(let version): "Version must be greater than 0, got \(version)."
        case .noSections: "Questionnaire must have at least one section."
        case .emptySection(let sectionId): "Section '\(sectionId)' must have at least one question."
        case .duplicateSectionId(let id): "Duplicate section id '\(id)'."
        case .duplicateQuestionId(let id): "Duplicate question id '\(id)'."
        case .emptyChoiceList(let listId): "Choice list '\(listId)' must have at least one choice."
        case .duplicateChoiceId(let id, let listId): "Duplicate choice id '\(id)' in list '\(listId)'."
        case .reservedChoiceId(let listId): "Choice id 'other' is reserved (list '\(listId)')."
        }
    }
}
