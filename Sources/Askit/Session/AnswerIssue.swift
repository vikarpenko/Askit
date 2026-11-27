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

        /// A short message that explains the problem to the user.
        public var message: String {
            switch self {
            case .required: "This question is required."
            case .notInteger: "Enter a whole number."
            case .invalidDate: "Enter a valid date."
            case .unknownChoice: "Choose one of the options."
            case .invalidCombination: "This option can't be combined with others."
            case .missingOtherText: "Please specify your answer."
            case .outOfRange: "The number is out of the allowed range."
            case .tooShort: "The answer is too short."
            case .tooLong: "The answer is too long."
            case .invalidFormat: "The answer has an invalid format."
            case .wrongSelectionCount: "Select a different number of options."
            }
        }
    }
}
