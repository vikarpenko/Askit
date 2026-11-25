import Foundation

/// One option in a ``ChoiceList``.
public struct Choice: Hashable, Identifiable, Sendable {

    /// The choice identifier stored in the answer.
    public let id: String

    /// The text shown to the user.
    public let text: LocalizedText

    /// Indicates if selecting this choice clears all other selections, for example "None of the above".
    public let isExclusive: Bool
}

extension Choice: Codable {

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
