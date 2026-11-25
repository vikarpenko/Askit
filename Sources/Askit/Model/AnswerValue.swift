import Foundation

/// The value of an answer.
///
/// Encoded as a plain JSON value: `"text"`, `42`, `true` or `["a", "b"]`.
public enum AnswerValue: Hashable, Sendable {

    /// Text, a date (`yyyy-MM-dd`), or a choice ID.
    case string(String)

    /// An integer, decimal, or rating value.
    case number(Double)

    /// A yes or no answer.
    case bool(Bool)

    /// Selected choice ids for multiple choice questions.
    case list([String])

    /// Indicates if the answer is empty, such as blank text or no selected choices.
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
                debugDescription: "Unsupported answer value."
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
