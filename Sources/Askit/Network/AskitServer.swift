import Foundation

public enum NetworkError: Error, Hashable, Sendable {
    case invalidResponse
    case httpStatus(Int)
}

public protocol AskitServerProtocol: Sendable {
    func questionnaire(id: String) async throws -> Questionnaire
    func send(_ response: Response) async throws
}

public struct AskitServer: AskitServerProtocol {
    private let baseURL: URL

    public init(baseURL: URL) {
        self.baseURL = baseURL
    }

    public func questionnaire(id: String) async throws -> Questionnaire {
        let request = URLRequest(url: baseURL.appending(path: "questionnaires/\(id)"))
        let data = try await perform(request)
        return try JSONDecoder().decode(Questionnaire.self, from: data)
    }

    public func send(_ response: Response) async throws {
        var request = URLRequest(url: baseURL.appending(path: "responses"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(response)

        _ = try await perform(request)
    }

    private func perform(_ request: URLRequest) async throws -> Data {
        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }

        guard (200..<300).contains(httpResponse.statusCode) else {
            throw NetworkError.httpStatus(httpResponse.statusCode)
        }

        return data
    }
}
