import Foundation

/// Errors thrown by ``HTTPAskitClient``.
public enum AskitClientError: Error, Equatable, Sendable {

    /// The received response is not an HTTP response.
    case invalidResponse

    /// The server returned an unsuccessful HTTP status code.
    case httpStatus(code: Int)

    /// The server refused the response permanently, so it shouldn't be sent again.
    case rejected(statusCode: Int)
}
