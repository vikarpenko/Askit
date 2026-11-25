import Foundation

public struct QuestionnaireSection: Codable, Hashable, Identifiable, Sendable {
    public let id: String
    public let title: LocalizedText
    public let description: LocalizedText?
    public let showIf: Condition?
    public let questions: [Question]
}
