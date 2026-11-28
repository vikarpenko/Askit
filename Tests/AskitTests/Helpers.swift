import Foundation
@testable import Askit

func makeQuestionnaire(
    questions: String,
    choiceLists: String = "[]",
    version: Int = 1,
    status: String = "active",
    language: String = "\"uk\"",
    title: String = "\"Test\""
) throws -> Questionnaire {
    let json = """
        {
          "id": "test",
          "version": \(version),
          "status": "\(status)",
          "language": \(language),
          "title": \(title),
          "choiceLists": \(choiceLists),
          "sections": [
            { "id": "main", "title": "Main", "questions": \(questions) }
          ]
        }
        """
    return try JSONDecoder().decode(Questionnaire.self, from: Data(json.utf8))
}

func temporaryDirectoryURL() -> URL {
    FileManager.default.temporaryDirectory.appending(path: "AskitTests-\(UUID().uuidString)")
}

actor MockClient: AskitClient {

    private var questionnaire: Questionnaire?
    private var sendError: Error?

    private(set) var sent: [Response] = []

    init(questionnaire: Questionnaire? = nil) {
        self.questionnaire = questionnaire
    }

    func setQuestionnaire(_ questionnaire: Questionnaire?) {
        self.questionnaire = questionnaire
    }

    func setSendError(_ error: Error?) {
        sendError = error
    }

    func questionnaire(id: String) async throws -> Questionnaire {
        guard let questionnaire else {
            throw URLError(.notConnectedToInternet)
        }
        return questionnaire
    }

    func send(_ response: Response) async throws {
        if let sendError {
            throw sendError
        }
        sent.append(response)
    }
}
