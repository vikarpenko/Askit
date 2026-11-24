import Foundation

/// Loads questionnaires and sends responses to a server.
///
/// Use ``HTTPAskitClient`` for a REST server, or conform your own type to load questionnaires from another source.
public protocol AskitClient: Sendable {

    /// Loads the latest version of a questionnaire.
    ///
    /// - Parameter id: The questionnaire identifier.
    /// - Returns: The decoded questionnaire.
    func questionnaire(id: String) async throws -> Questionnaire

    /// Sends a completed response to the server.
    ///
    /// Throw ``AskitClientError/rejected(statusCode:)`` if the server will never accept this response.
    /// Any other error keeps it in the queue to retry later.
    ///
    /// - Parameter response: The response to send.
    func send(_ response: Response) async throws
}
