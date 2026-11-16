import Foundation

public struct ChoiceList: Decodable, Equatable, Identifiable, Sendable {
    public let id: String
    public let choices: [Choice]
}

public struct Choice: Decodable, Equatable, Identifiable, Sendable {
    public let id: String
    public let text: String
    public let isExclusive: Bool

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        text = try container.decode(String.self, forKey: .text)
        isExclusive = try container.decodeIfPresent(Bool.self, forKey: .isExclusive) ?? false
    }

    private enum CodingKeys: String, CodingKey {
        case id, text
        case isExclusive = "exclusive"
    }
}
