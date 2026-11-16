import Foundation

public struct Question: Decodable, Equatable, Identifiable, Sendable {
    public let id: String
    public let type: QuestionType
    public let text: String
    public let hint: String?
    public let required: Bool
    public let choiceListId: String?
    public let allowOther: Bool
    public let multiline: Bool
    public let validators: [ValidationRule]
    public let showIf: Condition?

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        type = try container.decode(QuestionType.self, forKey: .type)
        text = try container.decode(String.self, forKey: .text)
        hint = try container.decodeIfPresent(String.self, forKey: .hint)
        required = try container.decodeIfPresent(Bool.self, forKey: .required) ?? false
        choiceListId = try container.decodeIfPresent(String.self, forKey: .choiceListId)
        allowOther = try container.decodeIfPresent(Bool.self, forKey: .allowOther) ?? false
        multiline = try container.decodeIfPresent(Bool.self, forKey: .multiline) ?? false
        validators = try container.decodeIfPresent([ValidationRule].self, forKey: .validators) ?? []
        showIf = try container.decodeIfPresent(Condition.self, forKey: .showIf)
    }

    private enum CodingKeys: String, CodingKey {
        case id, type, text, hint, required
        case choiceListId = "choiceList"
        case allowOther, multiline, validators, showIf
    }
}

public enum QuestionType: String, Decodable, Sendable {
    case text
    case integer
    case decimal
    case date
    case singleChoice
    case multipleChoice
    case rating
    case boolean
}
