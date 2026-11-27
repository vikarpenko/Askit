import Foundation

/// Errors thrown by ``AskitService``.
public enum AskitError: Error, Equatable, Sendable {

    /// The questionnaire from the server has mistakes and there is no cached version to use instead.
    case invalidQuestionnaire([QuestionnaireIssue])

    /// The questionnaire is not open for answers, for example it is a draft or retired.
    case inactiveQuestionnaire(Questionnaire.Status)
}
