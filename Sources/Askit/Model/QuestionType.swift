import Foundation

/// The question type and its options.
public enum QuestionType: Hashable, Sendable {
    /// Single-line or multiline text. Defaults to single-line text when decoding.
    case text(multiline: Bool)
    /// A whole number.
    case integer
    /// A decimal number.
    case decimal
    /// A rating from `min` to `max`. Defaults to a range of 1 to 5 when decoding.
    case rating(min: Int, max: Int)
    /// A date in `yyyy-MM-dd` format.
    case date
    /// A yes or no answer.
    case boolean
    /// One choice from a list.
    case singleChoice(ChoiceOptions)
    /// Several choices from a list.
    case multipleChoice(ChoiceOptions)

    /// The choice options, or `nil` for other question types.
    public var choiceOptions: ChoiceOptions? {
        switch self {
        case .singleChoice(let options), .multipleChoice(let options): options
        default: nil
        }
    }
}

/// Options for a choice question.
public struct ChoiceOptions: Hashable, Sendable {
    /// The identifier of the ``ChoiceList`` with the choices.
    public let choiceListId: String
    /// Indicates if the user can select "Other" and enter their own text. Defaults to `false` when decoding.
    public let allowOther: Bool

    /// The choice id used for the "Other" option when ``allowOther`` is `true`.
    public static let otherChoiceId = "other"
}

extension QuestionType: Codable {

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = try container.decode(String.self, forKey: .type)

        switch type {
        case "text":
            self = try .text(multiline: container.decodeIfPresent(Bool.self, forKey: .multiline) ?? false)

        case "integer": self = .integer
        case "decimal": self = .decimal

        case "rating":
            self = try .rating(
                min: container.decodeIfPresent(Int.self, forKey: .min) ?? 1,
                max: container.decodeIfPresent(Int.self, forKey: .max) ?? 5
            )

        case "date": self = .date
        case "boolean": self = .boolean
        case "singleChoice": self = try .singleChoice(ChoiceOptions(from: decoder))
        case "multipleChoice": self = try .multipleChoice(ChoiceOptions(from: decoder))

        default:
            throw DecodingError.dataCorruptedError(
                forKey: .type,
                in: container,
                debugDescription: "Unsupported question type '\(type)'."
            )
        }
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(typeName, forKey: .type)

        switch self {
        case .text(let multiline):
            try container.encode(multiline, forKey: .multiline)

        case let .rating(min, max):
            try container.encode(min, forKey: .min)
            try container.encode(max, forKey: .max)

        case .singleChoice(let options), .multipleChoice(let options):
            try options.encode(to: encoder)

        case .integer, .decimal, .date, .boolean:
            break
        }
    }

    private var typeName: String {
        switch self {
        case .text: "text"
        case .integer: "integer"
        case .decimal: "decimal"
        case .rating: "rating"
        case .date: "date"
        case .boolean: "boolean"
        case .singleChoice: "singleChoice"
        case .multipleChoice: "multipleChoice"
        }
    }

    private enum CodingKeys: String, CodingKey {
        case type, multiline, min, max
    }
}

extension ChoiceOptions: Codable {

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        choiceListId = try container.decode(String.self, forKey: .choiceListId)
        allowOther = try container.decodeIfPresent(Bool.self, forKey: .allowOther) ?? false
    }

    private enum CodingKeys: String, CodingKey {
        case choiceListId = "choiceList"
        case allowOther
    }
}
