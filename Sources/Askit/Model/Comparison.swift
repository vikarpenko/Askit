import Foundation

public struct Comparison: Hashable, Sendable {
    public let questionId: String
    public let operation: ComparisonOperator
    public let value: AnswerValue?
}

public enum ComparisonOperator: String, Codable, Hashable, Sendable {
    case equals
    case notEquals
    case lessThan
    case greaterThan
    case contains
    case isAnswered
    case unknown

    public init(from decoder: any Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        self = ComparisonOperator(rawValue: raw) ?? .unknown
    }
}

extension Comparison: Codable {

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        questionId = try container.decode(String.self, forKey: .questionId)
        operation = try container.decode(ComparisonOperator.self, forKey: .operation)

        if operation == .unknown {
            value = try? container.decodeIfPresent(AnswerValue.self, forKey: .value)
        } else {
            value = try container.decodeIfPresent(AnswerValue.self, forKey: .value)
        }
    }

    private enum CodingKeys: String, CodingKey {
        case questionId = "question"
        case operation = "operator"
        case value
    }
}
