import Foundation

public struct ChoiceList: Decodable, Hashable, Identifiable, Sendable {
    public let id: String
    public let choices: [Choice]

    public init(id: String, choices: [Choice]) {
        self.id = id
        self.choices = choices
    }
}
