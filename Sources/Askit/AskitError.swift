import Foundation

public enum AskitError: Error, Equatable, Sendable {
    case invalidQuestionnaire([QuestionnaireIssue])
}
