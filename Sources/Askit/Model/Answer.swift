import Foundation

public struct Answer: Codable, Hashable, Sendable {
    public let questionId: String
    public let value: AnswerValue
    public let otherText: String?
}
