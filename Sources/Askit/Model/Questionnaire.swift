import Foundation

public struct Questionnaire: Decodable, Equatable, Identifiable, Sendable {
    public let id: String
    public let version: Int
    public let status: QuestionnaireStatus
    public let defaultLanguage: String?
    public let title: String
    public let description: String?
    public let choiceLists: [ChoiceList]
    public let sections: [Section]

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        version = try container.decode(Int.self, forKey: .version)
        status = try container.decode(QuestionnaireStatus.self, forKey: .status)
        defaultLanguage = try container.decodeIfPresent(String.self, forKey: .defaultLanguage)
        title = try container.decode(String.self, forKey: .title)
        description = try container.decodeIfPresent(String.self, forKey: .description)
        choiceLists = try container.decodeIfPresent([ChoiceList].self, forKey: .choiceLists) ?? []
        sections = try container.decode([Section].self, forKey: .sections)
    }

    private enum CodingKeys: String, CodingKey {
        case id, version, status, defaultLanguage, title, description, choiceLists, sections
    }
}

public enum QuestionnaireStatus: String, Decodable, Sendable {
    case draft
    case active
    case retired
}
