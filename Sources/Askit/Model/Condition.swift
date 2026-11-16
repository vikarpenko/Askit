import Foundation

public struct Condition: Decodable, Equatable, Sendable {
    public let questionId: String
    public let operation: Operator
    public let value: AnswerValue?

    public enum Operator: String, Decodable, Sendable {
        case equals
        case notEquals
        case lessThan
        case greaterThan
        case contains
        case isAnswered
    }

    private enum CodingKeys: String, CodingKey {
        case questionId = "question"
        case operation = "operator"
        case value
    }
}
