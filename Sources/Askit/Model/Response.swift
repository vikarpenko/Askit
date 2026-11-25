import Foundation

/// A completed questionnaire, ready to be sent to the server.
///
/// Each response belongs to a specific questionnaire version.
/// Dates are encoded and decoded as ISO 8601 strings.
public struct Response: Hashable, Identifiable, Sendable {

    /// The unique response identifier.
    public let id: UUID

    /// The identifier of the answered questionnaire.
    public let questionnaireId: String

    /// The questionnaire version the response was filled for.
    public let questionnaireVersion: Int

    /// The language the questionnaire was shown in.
    public let language: String

    /// The date the user started filling the questionnaire.
    public let startedAt: Date

    /// The date the response was submitted.
    public let submittedAt: Date

    /// The answers to visible questions.
    public let answers: [Answer]
}

extension Response: Codable {

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decode(UUID.self, forKey: .id)
        questionnaireId = try container.decode(String.self, forKey: .questionnaireId)
        questionnaireVersion = try container.decode(Int.self, forKey: .questionnaireVersion)
        language = try container.decode(String.self, forKey: .language)
        startedAt = try Self.decodeDate(from: container, forKey: .startedAt)
        submittedAt = try Self.decodeDate(from: container, forKey: .submittedAt)
        answers = try container.decode([Answer].self, forKey: .answers)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(id, forKey: .id)
        try container.encode(questionnaireId, forKey: .questionnaireId)
        try container.encode(questionnaireVersion, forKey: .questionnaireVersion)
        try container.encodeIfPresent(language, forKey: .language)
        try container.encode(startedAt.formatted(.iso8601), forKey: .startedAt)
        try container.encode(submittedAt.formatted(.iso8601), forKey: .submittedAt)
        try container.encode(answers, forKey: .answers)
    }

    private enum CodingKeys: String, CodingKey {
        case id, questionnaireId, questionnaireVersion, language, startedAt, submittedAt, answers
    }

    private static func decodeDate(
        from container: KeyedDecodingContainer<CodingKeys>,
        forKey key: CodingKeys
    ) throws -> Date {
        try Date(container.decode(String.self, forKey: key), strategy: .iso8601)
    }
}
