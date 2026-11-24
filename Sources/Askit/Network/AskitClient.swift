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

/// An implementation of ``AskitClient`` that uses HTTP.
///
/// Endpoints:
/// - `GET {baseURL}/questionnaires/{id}`
/// - `POST {baseURL}/responses`
public struct HTTPAskitClient: AskitClient {

    private static let rejectionCodes: Set<Int> = [400, 413, 422]

    private let baseURL: URL
    private let session: URLSession
    private let headers: [String: String]

    /// Creates an HTTP client with the given configuration.
    ///
    /// - Parameters:
    ///   - baseURL: The server root, for example `https://example.com/api`.
    ///   - session: The URL session used for requests.
    ///   - headers: Headers added to every request.
    public init(baseURL: URL, session: URLSession = .shared, headers: [String: String] = [:]) {
        self.baseURL = baseURL
        self.session = session
        self.headers = headers
    }

    /// Fetches a questionnaire using `GET /questionnaires/{id}`.
    public func questionnaire(id: String) async throws -> Questionnaire {
        let url = baseURL.appending(path: "questionnaires").appending(path: id)
        let request = URLRequest(url: url)
        let data = try await execute(request)
        return try JSONDecoder().decode(Questionnaire.self, from: data)
    }

    /// Sends a response to `POST /responses`.
    ///
    /// - Throws: ``AskitClientError/rejected(statusCode:)`` for HTTP status codes 400, 413, and 422.
    public func send(_ response: Response) async throws {
        var request = URLRequest(url: baseURL.appending(path: "responses"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(response)

        do {
            _ = try await execute(request)
        } catch AskitClientError.httpStatus(let code) where Self.rejectionCodes.contains(code) {
            throw AskitClientError.rejected(statusCode: code)
        }
    }

    private func execute(_ request: URLRequest) async throws -> Data {
        var request = request

        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AskitClientError.invalidResponse
        }

        guard (200..<300).contains(httpResponse.statusCode) else {
            throw AskitClientError.httpStatus(code: httpResponse.statusCode)
        }

        return data
    }
}
