import Foundation

public struct AnswerIssue: Hashable, Sendable {

    public enum Kind: Hashable, Sendable {
        case required
        case outOfRange
        case tooShort
        case tooLong
        case invalidFormat
        case wrongSelectionCount
        case missingOtherText
        case notInteger
        case invalidDate
        case invalidCombination
        case unknownChoice
    }

    public let questionId: String
    public let kind: Kind
}
