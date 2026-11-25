import Foundation

/// A versioned questionnaire description loaded from the server.
public struct Questionnaire: Hashable, Identifiable, Sendable {

    /// The questionnaire identifier, the same for all versions.
    public let id: String

    /// The version number, increased on every change.
    public let version: Int

    /// The publication status.
    public let status: Status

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
        /// A status this version of Askit does not know.
        case unknown

        public init(from decoder: any Decoder) throws {
            let raw = try decoder.singleValueContainer().decode(String.self)
            self = Status(rawValue: raw) ?? .unknown
        }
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
        defaultLanguage = try container.decode(String.self, forKey: .defaultLanguage)
        title = try container.decode(LocalizedText.self, forKey: .title)
        description = try container.decodeIfPresent(LocalizedText.self, forKey: .description)
        choiceLists = try container.decodeIfPresent([ChoiceList].self, forKey: .choiceLists) ?? []
        sections = try container.decode([QuestionnaireSection].self, forKey: .sections)
    }

    private enum CodingKeys: String, CodingKey {
        case id, version, status, defaultLanguage, title, description, choiceLists, sections
    }
}
