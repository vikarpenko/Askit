import Foundation

public actor AskitService {

    private let client: any AskitClient
    private let cache: QuestionnaireCache
    private let drafts: JSONStore
    private let queue: ResponseQueue
    private var isSending = false

    public init(client: any AskitClient, directory: URL) {
        self.client = client
        cache = QuestionnaireCache(store: JSONStore(directory: directory.appending(path: "questionnaires")))
        drafts = JSONStore(directory: directory.appending(path: "drafts"))
        queue = ResponseQueue(directory: directory.appending(path: "responses"))
    }

    public func questionnaire(id: String) async throws -> Questionnaire {
        do {
            let questionnaire = try await client.questionnaire(id: id)

            let issues = QuestionnaireValidator.validate(questionnaire)
            guard issues.isEmpty else {
                throw AskitError.invalidQuestionnaire(issues)
            }

            try? cache.save(questionnaire)
            return questionnaire
        } catch {
            guard let cached = try cache.latest(id: id) else {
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
        try queue.add(response)
        try? drafts.delete(session.questionnaire.id)
        await sendPendingResponses()
    }

    public func sendPendingResponses() async {
        guard !isSending else { return }

        isSending = true
        defer { isSending = false }

        for response in queue.pending() {
            do {
                try await client.send(response)
                try? queue.remove(response.id)
            } catch AskitClientError.rejected {
                try? queue.reject(response)
            } catch {
                break
            }
        }
    }
}
