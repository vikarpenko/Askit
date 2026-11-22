import Foundation

public struct AskitService {

    private let server: AskitServerProtocol
    private let questionnaires: JSONStore
    private let drafts: JSONStore

    public init(server: any AskitServerProtocol, directory: URL) {
        self.server = server
        questionnaires = JSONStore(directory: directory.appending(path: "questionnaires"))
        drafts = JSONStore(directory: directory.appending(path: "drafts"))
    }

    public func questionnaire(id: String) async throws -> Questionnaire {
        do {
            let questionnaire = try await server.questionnaire(id: id)
            try? questionnaires.save(questionnaire, as: id)
            return questionnaire
        } catch {
            guard let cached = try questionnaires.load(Questionnaire.self, from: id) else {
                throw error
            }
            return cached
        }
    }

    public func startSession(questionnaireId: String, language: String? = nil) async throws -> FormSession {
        let questionnaire = try await questionnaire(id: questionnaireId)

        if let draft = try? drafts.load(Draft.self, from: questionnaireId),
           let session = try? FormSession(questionnaire: questionnaire, draft: draft) {
            return session
        }
        return FormSession(questionnaire: questionnaire, language: language)
    }

    public func saveDraft(_ session: FormSession) throws {
        try drafts.save(session.makeDraft(), as: session.questionnaire.id)
    }

    public func submit(_ session: FormSession) async throws {
        let response = try session.makeResponse()
        try await server.send(response)
        try drafts.delete(session.questionnaire.id)
    }
}
