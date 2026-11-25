import Foundation

/// A single question in a questionnaire.
public struct Question: Hashable, Identifiable, Sendable {

    /// The unique question identifier, used in answers and conditions.
    public let id: String

    /// The input type and its options.
    public let type: QuestionType

    /// The question text.
    public let text: LocalizedText

    /// Optional help text shown under the question.
    public let hint: LocalizedText?

    /// Indicates if the question must be answered before submission.
    public let isRequired: Bool

    /// Extra rules the answer must satisfy, such as a number range.
    public let validators: [ValidationRule]

    /// The condition that must be true to show the question.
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
