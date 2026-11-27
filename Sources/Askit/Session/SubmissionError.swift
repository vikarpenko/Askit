import Foundation

/// The error thrown when a response is created from invalid answers.
public enum SubmissionError: LocalizedError, Equatable, Sendable {
    /// Some visible questions have issues, such as a missing required answer.
    case invalidAnswers([AnswerIssue])

    public var errorDescription: String? {
       switch self {
       case .invalidAnswers(let issues):
           "\(issues.count) answer(s) need attention."
       }
   }
}
