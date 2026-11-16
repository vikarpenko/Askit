import Foundation

public enum AnswerValue: Equatable, Sendable {
    case string(String)
    case number(Double)
    case bool(Bool)
    case list([String])

    public var isEmpty: Bool {
        switch self {
        case .string(let value): value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case .list(let value): value.isEmpty
        case .number, .bool: false
        }
    }
}

extension AnswerValue: Codable {

    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()

        if let value = try? container.decode(Bool.self) {
            self = .bool(value)

        } else if let value = try? container.decode(Double.self) {
            self = .number(value)

        } else if let value = try? container.decode(String.self) {
            self = .string(value)

        } else if let value = try? container.decode([String].self) {
            self = .list(value)

        } else {
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Unsupported value"
            )
        }
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()

        switch self {
        case .string(let value): try container.encode(value)
        case .number(let value): try container.encode(value)
        case .bool(let value): try container.encode(value)
        case .list(let value): try container.encode(value)
        }
    }
}
