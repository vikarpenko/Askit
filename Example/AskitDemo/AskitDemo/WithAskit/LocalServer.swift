import Foundation
import Askit

struct LocalServer: AskitClient {

    func questionnaire(id: String) async throws -> Questionnaire {
        guard let url = Bundle.main.url(forResource: id, withExtension: "json") else {
            throw URLError(.fileDoesNotExist)
        }
        return try JSONDecoder().decode(Questionnaire.self, from: Data(contentsOf: url))
    }

    func send(_ response: Response) async throws {
        print("Sent:", response)
    }
}
