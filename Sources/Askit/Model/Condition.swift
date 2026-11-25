import Foundation

/// A rule that decides whether a section or question is shown.
///
/// Decoded from `{"all": [...]}`, `{"any": [...]}` or a single comparison
/// like `{"question": "age", "operator": "greaterThan", "value": 18}`.
public enum Condition: Hashable, Sendable {

    /// True when the comparison matches.
    case comparison(Comparison)

    /// True when every condition is true.
    case all([Condition])

    /// True when at least one condition is true.
    case any([Condition])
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
