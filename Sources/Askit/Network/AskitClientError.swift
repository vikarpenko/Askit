import Foundation

public enum AskitClientError: Error, Hashable, Sendable {
    case invalidResponse
    case httpStatus(code: Int)
    case rejected(statusCode: Int)
}
