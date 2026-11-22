import Foundation
@testable import Askit

func makeQuestionnaire(questions: String, choiceLists: String = "[]", version: Int = 1) throws -> Questionnaire {
    let json = """
        {
          "id": "test",
          "version": \(version),
          "status": "active",
          "defaultLanguage": "uk",
          "title": "Test",
          "choiceLists": \(choiceLists),
          "sections": [
            { "id": "main", "title": "Main", "questions": \(questions) }
          ]
        }
        """
    return try JSONDecoder().decode(Questionnaire.self, from: Data(json.utf8))
}
