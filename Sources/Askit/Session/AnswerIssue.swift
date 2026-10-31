import Foundation

public struct AnswerIssue: Equatable {
    public enum Kind: Equatable {
        case required
    }

    public let questionId: String
    public let kind: Kind
}
