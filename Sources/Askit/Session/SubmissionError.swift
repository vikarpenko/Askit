import Foundation

/// The error thrown when a response is created from invalid answers.
public enum SubmissionError: Error, Equatable, Sendable {
    /// Some visible questions have issues, such as a missing required answer.
    case invalidAnswers([AnswerIssue])
}
