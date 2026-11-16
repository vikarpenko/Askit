import Foundation

public struct Response: Codable, Equatable, Sendable {
    public let responseId: String
    public let formId: String
    public let formVersion: Int
    public let language: String?
    public let startedAt: Date
    public let submittedAt: Date
    public let answers: [Answer]
}
