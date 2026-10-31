import Foundation

public struct AnswerIssue: Equatable {
    public enum Kind: Equatable {
        case required
        case outOfRange
        case tooLong
        case invalidFormat
        case wrongSelectionCount
    }

    public let questionId: String
    public let kind: Kind
}
