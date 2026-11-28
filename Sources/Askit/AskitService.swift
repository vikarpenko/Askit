import Foundation

/// The entry point of Askit: loads questionnaires, keeps drafts and sends response submissions.
///
/// Questionnaires are cached, so the last loaded version works offline.
/// Responses are queued and sent when the server is available.
public actor AskitService {

    private let client: AskitClient
    private let cache: JSONStore
    private let drafts: JSONStore
    private let queue: ResponseQueue
    private var isSending = false

    /// Creates a service.
    ///
    /// - Parameters:
    ///   - client: The client that loads questionnaires and sends responses.
    ///   - directory: The folder where questionnaires, drafts and pending responses are kept offline.
    public init(client: AskitClient, directory: URL) {
        self.client = client
        cache = JSONStore(directory: directory.appending(path: "questionnaires"))
        drafts = JSONStore(directory: directory.appending(path: "drafts"))
        queue = ResponseQueue(directory: directory.appending(path: "responses"))
    }

    /// Loads an active questionnaire from the server.
    /// Falls back to the latest cached version if loading fails.
    ///
    /// - Parameter id: The questionnaire identifier.
    /// - Returns: An active questionnaire.
    /// - Throws: An error if the questionnaire is inactive or cannot be loaded.
    public func fetchQuestionnaire(id: String) async throws -> Questionnaire {
        let questionnaire = try await loadQuestionnaire(id: id)

        guard questionnaire.status == .active else {
            throw AskitError.inactiveQuestionnaire(questionnaire.status)
        }

        return questionnaire
    }

    /// Starts a new session or restores a saved draft.
    /// Starts fresh if the draft is invalid or outdated.
    ///
    /// - Parameters:
    ///   - questionnaireId: The questionnaire identifier.
    ///   - language: The preferred language. Defaults to the device language.
    /// - Returns: The session and whether the draft was invalid.
    /// - Throws: An error if the questionnaire or draft cannot be loaded.
    public func startSession(
        questionnaireId: String,
        language: String? = nil
    ) async throws -> (session: FormSession, isDraftOutdated: Bool) {

        let questionnaire = try await fetchQuestionnaire(id: questionnaireId)
        let language = language ?? Locale.current.language.languageCode?.identifier
        let newSession = FormSession(questionnaire: questionnaire, language: language)

        do {
            guard let draft = try drafts.load(Draft.self, from: questionnaireId) else {
                return (newSession, false)
            }
            return (try FormSession(questionnaire: questionnaire, draft: draft), false)
        } catch is DraftError, is DecodingError {
            try? drafts.delete(questionnaireId)
            return (newSession, true)
        }
    }

    /// Saves the current session as a draft.
    ///
    /// - Parameter session: The session to save.
    public func saveDraft(_ session: FormSession) throws {
        try drafts.save(session.makeDraft(), as: session.questionnaire.id)
    }

    /// Saves a response locally and attempts to send pending responses.
    ///
    /// - Parameter response: The response to submit.
    /// - Throws: An error if the response cannot be saved.
    public func submit(_ response: Response) async throws {
        try queue.add(response)
        try? drafts.delete(response.questionnaireId)
        try? await sendPending()
    }

    /// Sends pending responses, oldest first.
    ///
    /// Rejected responses are removed from the queue.
    /// Stops on a sending error and retries on the next call.
    /// Responses submitted while sending are sent in the same call.
    ///
    /// - Throws: An error if the queue cannot be read or updated.
    public func sendPending() async throws {
        guard !isSending else { return }

        isSending = true
        defer { isSending = false }

        while let response = try queue.pending().first {
            do {
                try await client.send(response)
            } catch AskitClientError.rejected {
                try queue.reject(response)
                continue
            } catch {
                return
            }

            try queue.remove(response.id)
        }
    }

    /// Returns responses permanently rejected by the server.
    ///
    /// - Throws: An error if the rejected responses cannot be read.
    public func rejectedResponses() throws -> [Response] {
        try queue.rejectedResponses()
    }

    private func loadQuestionnaire(id: String) async throws -> Questionnaire {
        do {
            let questionnaire = try await client.questionnaire(id: id)

            let issues = QuestionnaireValidator.validate(questionnaire)
            guard issues.isEmpty else {
                throw AskitError.invalidQuestionnaire(issues)
            }

            try? cache.save(questionnaire, as: questionnaire.id)
            return questionnaire
        } catch {
            guard let cached = try? cache.load(Questionnaire.self, from: id) else {
                throw error
            }
            return cached
        }
    }
}
