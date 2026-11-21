import Foundation

public struct ChoiceList: Codable, Hashable, Identifiable, Sendable {
    public let id: String
    public let choices: [Choice]
}
