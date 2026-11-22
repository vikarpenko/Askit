import Foundation

public enum Condition: Hashable, Sendable {
    case comparison(Comparison)
    case all([Condition])
    case any([Condition])
}

public extension Condition {

    struct Comparison: Hashable, Sendable {
        public let questionId: String
        public let operation: Operator
        public let value: AnswerValue?
    }

    enum Operator: String, Codable, Hashable, Sendable {
        case equals
        case notEquals
        case lessThan
        case greaterThan
        case contains
        case isAnswered
        case unknown

        public init(from decoder: any Decoder) throws {
            let raw = try decoder.singleValueContainer().decode(String.self)
            self = Operator(rawValue: raw) ?? .unknown
        }
    }
}

extension Condition.Comparison: Codable {

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        questionId = try container.decode(String.self, forKey: .questionId)
        operation = try container.decode(Condition.Operator.self, forKey: .operation)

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

extension Condition: Codable {

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        if let conditions = try container.decodeIfPresent([Condition].self, forKey: .all) {
            self = .all(conditions)
        } else if let conditions = try container.decodeIfPresent([Condition].self, forKey: .any) {
            self = .any(conditions)
        } else {
            self = .comparison(try Comparison(from: decoder))
        }
    }

    public func encode(to encoder: any Encoder) throws {
        switch self {
        case .comparison(let comparison):
            try comparison.encode(to: encoder)

        case .all(let conditions):
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(conditions, forKey: .all)

        case .any(let conditions):
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(conditions, forKey: .any)
        }
    }

    private enum CodingKeys: String, CodingKey {
        case all, any
    }
}
