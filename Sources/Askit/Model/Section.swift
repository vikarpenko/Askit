import Foundation

public struct Section: Decodable, Equatable, Identifiable {
    public let id: String
    public let title: String
    public let description: String?
    public let showIf: Condition?
    public let questions: [Question]
}
