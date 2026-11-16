import Foundation

public struct Answer: Codable, Equatable, Sendable {
    public let questionId: String
    public let value: AnswerValue
    public let otherText: String?
}
