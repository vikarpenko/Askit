import Foundation

public struct Section: Decodable, Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let description: String?
    public let showIf: Condition?
    public let questions: [Question]
}
