import Foundation

public enum AnswerValue: Equatable {
    case string(String)
    case int(Int)
    case double(Double)
    case bool(Bool)
    case list([String])
}

extension AnswerValue: Codable {

    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()

        if let value = try? container.decode(Bool.self) {
            self = .bool(value)

        } else if let value = try? container.decode(Int.self) {
            self = .int(value)

        } else if let value = try? container.decode(Double.self) {
            self = .double(value)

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
        case .int(let value): try container.encode(value)
        case .double(let value): try container.encode(value)
        case .bool(let value): try container.encode(value)
        case .list(let value): try container.encode(value)
        }
    }
}
