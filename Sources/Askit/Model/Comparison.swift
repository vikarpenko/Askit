import Foundation

/// Compares the answer to a question with a value.
public struct Comparison: Hashable, Sendable {

    /// The question whose answer is compared.
    public let questionId: String

    /// How the answer is compared.
    public let operation: Operator

    /// The value to compare with. Not needed for ``ComparisonOperator/isAnswered``.
    public let value: AnswerValue?

    /// The way an answer is compared with a value.
    public enum Operator: String, Codable, Hashable, Sendable {
        /// The answer equals the value. For multiple choice, order does not matter.
        case equals
        /// The answer differs from the value.
        case notEquals
        /// The answer is less than the value. Works with numbers and dates.
        case lessThan
        /// The answer is greater than the value. Works with numbers and dates.
        case greaterThan
        /// The selected choices include the value.
        case contains
        /// The question has any non-empty answer. The value is ignored.
        case isAnswered
    }
}

extension Comparison: Codable {

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        questionId = try container.decode(String.self, forKey: .questionId)
        operation = try container.decode(Operator.self, forKey: .operation)
        value = try container.decodeIfPresent(AnswerValue.self, forKey: .value)
    }

    private enum CodingKeys: String, CodingKey {
        case questionId = "question"
        case operation = "operator"
        case value
    }
}
