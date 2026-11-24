import Foundation

public protocol AskitClient: Sendable {
    func questionnaire(id: String) async throws -> Questionnaire
    func send(_ response: Response) async throws
}

public struct HTTPAskitClient: AskitClient {

    private static let rejectionCodes: Set<Int> = [400, 413, 422]

    private let baseURL: URL
    private let session: URLSession
    private let headers: [String: String]

    public init(baseURL: URL, session: URLSession = .shared, headers: [String: String] = [:]) {
        self.baseURL = baseURL
        self.session = session
        self.headers = headers
    }

    public func questionnaire(id: String) async throws -> Questionnaire {
        let url = baseURL.appending(path: "questionnaires").appending(path: id)
        let request = URLRequest(url: url)
        let data = try await execute(request)
        return try JSONDecoder().decode(Questionnaire.self, from: data)
    }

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
