import Foundation

public enum ValidationRule: Equatable, Sendable {
    case range(min: Double?, max: Double?)
    case length(max: Int)
    case format(TextFormat)
    case selection(min: Int?, max: Int?)

    public enum TextFormat: String, Decodable, Sendable {
        case email, phone
    }
}

extension ValidationRule: Decodable {

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        switch try container.decode(Kind.self, forKey: .type) {
        case .range:
            self = try .range(
                min: container.decodeIfPresent(Double.self, forKey: .min),
                max: container.decodeIfPresent(Double.self, forKey: .max)
            )

        case .length:
            self = try .length(max: container.decode(Int.self, forKey: .max))

        case .format:
            self = try .format(container.decode(TextFormat.self, forKey: .format))

        case .selection:
            self = try .selection(
                min: container.decodeIfPresent(Int.self, forKey: .min),
                max: container.decodeIfPresent(Int.self, forKey: .max)
            )
        }
    }

    private enum Kind: String, Decodable {
        case range, length, format, selection
    }

    private enum CodingKeys: String, CodingKey {
        case type, min, max, format
    }
}
