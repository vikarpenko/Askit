import Foundation

/// An answer to one question in a ``Response``.
public struct Answer: Codable, Hashable, Sendable {

    /// The identifier of the answered question.
    public let questionId: String

    /// The answer value.
    public let value: AnswerValue

    /// The text entered for the "Other" choice, if it was selected.
    public let otherText: String?
}
