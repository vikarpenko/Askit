import Foundation

public struct Condition: Decodable, Equatable {
    public let question: String
    public let operation: Operator
    public let value: AnswerValue?

    public enum Operator: String, Decodable {
        case equals
        case notEquals
        case lessThan
        case greaterThan
        case contains
        case isAnswered
    }
}
