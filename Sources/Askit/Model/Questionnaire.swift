import Foundation

public struct Questionnaire: Codable, Hashable, Identifiable, Sendable {
    public let id: String
    public let version: Int
    public let status: Status
    public let defaultLanguage: String
    public let title: LocalizedText
    public let description: LocalizedText?
    public let choiceLists: [ChoiceList]
    public let sections: [QuestionnaireSection]
}

extension Questionnaire {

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

public extension Questionnaire {

    func choices(for question: Question) -> [Choice] {
        guard let listId = question.type.choiceOptions?.choiceListId else { return [] }
        return choiceLists.first { $0.id == listId }?.choices ?? []
    }

    enum Status: String, Codable, Hashable, Sendable {
        case draft
        case active
        case retired
        case unknown

        public init(from decoder: any Decoder) throws {
            let raw = try decoder.singleValueContainer().decode(String.self)
            self = Status(rawValue: raw) ?? .unknown
        }
    }
}
