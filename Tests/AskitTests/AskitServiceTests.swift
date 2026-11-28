import Foundation
import Testing
@testable import Askit

@Suite("AskitService")
struct AskitServiceTests {

    let questions = """
        [{ "id": "name",
           "type": "text",
           "text": "Name" }]
        """

    @Test func usesCacheWhenOffline() async throws {
        let questionnaire = try makeQuestionnaire(questions: questions)
        let client = MockClient(questionnaire: questionnaire)
        let service = AskitService(client: client, directory: temporaryDirectoryURL())

        _ = try await service.fetchQuestionnaire(id: "test")
        await client.setQuestionnaire(nil)

        #expect(try await service.fetchQuestionnaire(id: "test") == questionnaire)
    }

    @Test func rejectsInactiveQuestionnaire() async throws {
        let client = MockClient(questionnaire: try makeQuestionnaire(questions: questions, status: "retired"))
        let service = AskitService(client: client, directory: temporaryDirectoryURL())

        await #expect(throws: AskitError.inactiveQuestionnaire(.retired)) {
            try await service.fetchQuestionnaire(id: "test")
        }
    }

    @Test func discardsOutdatedDraft() async throws {
        let client = MockClient(questionnaire: try makeQuestionnaire(questions: questions, version: 1))
        let service = AskitService(client: client, directory: temporaryDirectoryURL())

        var (session, _) = try await service.startSession(questionnaireId: "test")
        _ = session.setAnswer(.string("Anna"), for: "name")
        try await service.saveDraft(session)

        await client.setQuestionnaire(try makeQuestionnaire(questions: questions, version: 2))
        let updated = try await service.startSession(questionnaireId: "test")
        #expect(updated.isDraftOutdated)
        #expect(updated.session.answers.isEmpty)

        let again = try await service.startSession(questionnaireId: "test")
        #expect(!again.isDraftOutdated)
    }

    @Test func doesNotRetryRejectedResponse() async throws {
        let client = MockClient(questionnaire: try makeQuestionnaire(questions: questions))
        let service = AskitService(client: client, directory: temporaryDirectoryURL())
        let (session, _) = try await service.startSession(questionnaireId: "test")

        await client.setSendError(AskitClientError.rejected(statusCode: 422))
        try await service.submit(session.makeResponse())

        await client.setSendError(nil)
        try await service.sendPending()
        #expect(await client.sent.isEmpty)
    }

    @Test func retriesAfterNetworkError() async throws {
        let client = MockClient(questionnaire: try makeQuestionnaire(questions: questions))
        let service = AskitService(client: client, directory: temporaryDirectoryURL())
        let (session, _) = try await service.startSession(questionnaireId: "test")
        let response = try session.makeResponse()

        await client.setSendError(URLError(.notConnectedToInternet))
        try await service.submit(response)
        #expect(await client.sent.isEmpty)

        await client.setSendError(nil)
        try await service.sendPending()
        #expect(await client.sent.map(\.id) == [response.id])
    }
}
