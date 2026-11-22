import Foundation

public enum QuestionType: Hashable, Sendable {
    case text(multiline: Bool)
    case integer
    case decimal
    case rating(min: Int, max: Int)
    case date
    case boolean
    case singleChoice(ChoiceOptions)
    case multipleChoice(ChoiceOptions)
    case unknown(type: String)

    public var choiceOptions: ChoiceOptions? {
        switch self {
        case .singleChoice(let options), .multipleChoice(let options): options
        default: nil
        }
    }
}

public struct ChoiceOptions: Hashable, Sendable {
    public let choiceListId: String
    public let allowOther: Bool
}

extension QuestionType: Codable {

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = try container.decode(String.self, forKey: .type)

        switch type {
        case "text": self = try .text(multiline: container.decodeIfPresent(Bool.self, forKey: .multiline) ?? false)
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
        default: self = .unknown(type: type)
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

        case .integer, .decimal, .date, .boolean, .unknown:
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
        case .unknown(let type): type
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
