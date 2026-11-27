import Foundation

/// An implementation of ``AskitClient`` that uses HTTP.
///
/// Endpoints:
/// - `GET {baseURL}/questionnaires/{id}`
/// - `POST {baseURL}/responses`
public struct HTTPAskitClient: AskitClient {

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
        let url = baseURL.appending(path: "questionnaires").appending(component: id)
        let request = URLRequest(url: url)
        let data = try await execute(request)
        return try JSONDecoder().decode(Questionnaire.self, from: data)
    }

    /// Sends a response to `POST /responses`.
    ///
    /// - Throws: ``AskitClientError/rejected(statusCode:)`` for client errors (4xx) that will fail
    ///   the same way on every retry. Codes 401, 403, 408 and 429 are retried later instead.
    public func send(_ response: Response) async throws {
        var request = URLRequest(url: baseURL.appending(path: "responses"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(response)

        do {
            _ = try await execute(request)
        } catch AskitClientError.httpStatus(let code) where Self.isRejection(code) {
            throw AskitClientError.rejected(statusCode: code)
        }
    }

    private static func isRejection(_ code: Int) -> Bool {
        (400..<500).contains(code) && ![401, 403, 408, 429].contains(code)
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
