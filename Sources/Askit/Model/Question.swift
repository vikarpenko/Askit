import Foundation

public struct Question: Hashable, Identifiable, Sendable {
    public let id: String
    public let type: QuestionType
    public let text: LocalizedText
    public let hint: LocalizedText?
    public let isRequired: Bool
    public let validators: [ValidationRule]
    public let showIf: Condition?
}

extension Question: Codable {

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decode(String.self, forKey: .id)
        type = try QuestionType(from: decoder)
        text = try container.decode(LocalizedText.self, forKey: .text)
        hint = try container.decodeIfPresent(LocalizedText.self, forKey: .hint)
        isRequired = try container.decodeIfPresent(Bool.self, forKey: .isRequired) ?? false
        validators = try container.decodeIfPresent([ValidationRule].self, forKey: .validators) ?? []
        showIf = try container.decodeIfPresent(Condition.self, forKey: .showIf)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(id, forKey: .id)
        try type.encode(to: encoder)
        try container.encode(text, forKey: .text)
        try container.encodeIfPresent(hint, forKey: .hint)
        try container.encode(isRequired, forKey: .isRequired)
        try container.encode(validators, forKey: .validators)
        try container.encodeIfPresent(showIf, forKey: .showIf)
    }

    private enum CodingKeys: String, CodingKey {
        case id, text, hint
        case isRequired = "required"
        case validators, showIf
    }
}
