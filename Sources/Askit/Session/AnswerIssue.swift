import Foundation

/// A problem with the answer to one question that blocks submitting.
public struct AnswerIssue: Equatable, Sendable {

    /// The question with the problem.
    public let questionId: String

    /// What is wrong with the answer.
    public let kind: Kind

    /// The kind of problem with an answer.
    public enum Kind: Equatable, Sendable {
        /// A required question has no answer.
        case required
        /// A whole number was expected.
        case notInteger
        /// The date is not a real date in `yyyy-MM-dd` format.
        case invalidDate
        /// The choice is not in the question's list.
        case unknownChoice
        /// An exclusive choice, such as "None of the above", is selected together with others.
        case invalidCombination
        /// "Other" is selected, but its text is empty.
        case missingOtherText
        /// The number is outside the allowed range or rating scale.
        case outOfRange
        /// The text is shorter than allowed.
        case tooShort
        /// The text is longer than allowed.
        case tooLong
        /// The text is not a valid email or phone number.
        case invalidFormat
        /// Too few or too many choices are selected.
        case wrongSelectionCount
    }
}
