import Foundation

public enum ValidationRule: Hashable, Sendable {
    case range(min: Double?, max: Double?)
    case length(min: Int?, max: Int?)
    case format(TextFormat)
    case selection(min: Int?, max: Int?)
    case unknown(type: String)

    public enum TextFormat: String, Codable, Hashable, Sendable {
        case email, phone, unknown

        public init(from decoder: any Decoder) throws {
            let raw = try decoder.singleValueContainer().decode(String.self)
            self = TextFormat(rawValue: raw) ?? .unknown
        }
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
            self = .unknown(type: type)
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

        case .unknown(let type):
            try container.encode(type, forKey: .type)
        }
    }

    private enum CodingKeys: String, CodingKey {
        case type, min, max, format
    }

    private enum RuleType: String {
        case range, length, format, selection
    }
}
