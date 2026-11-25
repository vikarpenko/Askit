import Foundation

/// An extra rule an answer must satisfy.
public enum ValidationRule: Hashable, Sendable {
    /// A number between `min` and `max`, inclusive.
    case range(min: Double?, max: Double?)
    /// Text with a length between `min` and `max` characters.
    case length(min: Int?, max: Int?)
    /// Text in a specific format.
    case format(TextFormat)
    /// Between `min` and `max` selected choices.
    case selection(min: Int?, max: Int?)

    /// A text format checked by ``ValidationRule/format(_:)``.
    public enum TextFormat: String, Codable, Hashable, Sendable {
        /// An email address.
        case email
        /// A phone number.
        case phone
    }
}

extension ValidationRule: Codable {

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = try container.decode(String.self, forKey: .type)

        switch RuleType(rawValue: type) {
        case .range:
            self = try .range(
                min: container.decodeIfPresent(Double.self, forKey: .min),
                max: container.decodeIfPresent(Double.self, forKey: .max)
            )

        case .length:
            self = try .length(
                min: container.decodeIfPresent(Int.self, forKey: .min),
                max: container.decodeIfPresent(Int.self, forKey: .max)
            )

        case .format:
            self = try .format(container.decode(TextFormat.self, forKey: .format))

        case .selection:
            self = try .selection(
                min: container.decodeIfPresent(Int.self, forKey: .min),
                max: container.decodeIfPresent(Int.self, forKey: .max)
            )

        case nil:
            throw DecodingError.dataCorruptedError(
                forKey: .type,
                in: container,
                debugDescription: "Unsupported validation rule '\(type)'."
            )
        }
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        switch self {
        case let .range(min, max):
            try container.encode(RuleType.range.rawValue, forKey: .type)
            try container.encodeIfPresent(min, forKey: .min)
            try container.encodeIfPresent(max, forKey: .max)

        case let .length(min, max):
            try container.encode(RuleType.length.rawValue, forKey: .type)
            try container.encodeIfPresent(min, forKey: .min)
            try container.encodeIfPresent(max, forKey: .max)

        case .format(let format):
            try container.encode(RuleType.format.rawValue, forKey: .type)
            try container.encode(format, forKey: .format)

        case let .selection(min, max):
            try container.encode(RuleType.selection.rawValue, forKey: .type)
            try container.encodeIfPresent(min, forKey: .min)
            try container.encodeIfPresent(max, forKey: .max)
        }
    }

    private enum CodingKeys: String, CodingKey {
        case type, min, max, format
    }

    private enum RuleType: String {
        case range, length, format, selection
    }
}
