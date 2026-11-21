import Foundation

public struct Choice: Hashable, Identifiable, Sendable {
    public let id: String
    public let text: LocalizedText
    public let isExclusive: Bool
}

extension Choice: Decodable {

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decode(String.self, forKey: .id)
        text = try container.decode(LocalizedText.self, forKey: .text)
        isExclusive = try container.decodeIfPresent(Bool.self, forKey: .isExclusive) ?? false
    }

    private enum CodingKeys: String, CodingKey {
        case id, text
        case isExclusive = "exclusive"
    }
}
