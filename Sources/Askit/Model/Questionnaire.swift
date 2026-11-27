import Foundation

/// A versioned questionnaire description loaded from the server.
public struct Questionnaire: Hashable, Identifiable, Sendable {

    /// The questionnaire identifier, the same for all versions.
    public let id: String

    /// The version number, increased on every change.
    public let version: Int

    /// The publication status.
    public let status: Status

    /// Supported languages. The first is the default.
    public let languages: [String]

    /// The language used when a text has no translation for the user's language.
    public let defaultLanguage: String

    /// The questionnaire title.
    public let title: LocalizedText

    /// Optional text shown under the title.
    public let description: LocalizedText?

    /// Choice lists shared by choice questions.
    public let choiceLists: [ChoiceList]

    /// The sections in display order.
    public let sections: [QuestionnaireSection]

    /// The publication status of a questionnaire.
    public enum Status: String, Codable, Hashable, Sendable {
        /// Not published yet.
        case draft
        /// Open for responses.
        case active
        /// No longer accepts responses.
        case retired
    }

    /// Returns the choices for a choice question, or an empty array for other types.
    public func choices(for question: Question) -> [Choice] {
        guard let listId = question.type.choiceOptions?.choiceListId else { return [] }
        return choiceLists.first { $0.id == listId }?.choices ?? []
    }
}

extension Questionnaire: Codable {

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decode(String.self, forKey: .id)
        version = try container.decode(Int.self, forKey: .version)
        status = try container.decode(Status.self, forKey: .status)
        title = try container.decode(LocalizedText.self, forKey: .title)
        description = try container.decodeIfPresent(LocalizedText.self, forKey: .description)
        choiceLists = try container.decodeIfPresent([ChoiceList].self, forKey: .choiceLists) ?? []
        sections = try container.decode([QuestionnaireSection].self, forKey: .sections)

        if let language = try? container.decode(String.self, forKey: .language) {
            languages = [language]
        } else {
            languages = try container.decode([String].self, forKey: .language)
        }

        guard let first = languages.first else {
            throw DecodingError.dataCorruptedError(
                forKey: .language,
                in: container,
                debugDescription: "At least one language is required."
            )
        }
        defaultLanguage = first
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(id, forKey: .id)
        try container.encode(version, forKey: .version)
        try container.encode(status, forKey: .status)
        try container.encode(languages, forKey: .language)
        try container.encode(title, forKey: .title)
        try container.encodeIfPresent(description, forKey: .description)
        try container.encode(choiceLists, forKey: .choiceLists)
        try container.encode(sections, forKey: .sections)
    }

    private enum CodingKeys: String, CodingKey {
        case id, version, status, language, title, description, choiceLists, sections
    }
}
