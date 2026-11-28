import Foundation
import Testing
@testable import Askit

@Suite("ResponseQueue")
struct ResponseQueueTests {

    @Test func rejectsCorruptedFile() throws {
        let directory = temporaryDirectoryURL()
        let queue = ResponseQueue(directory: directory)

        let pending = directory.appending(path: "pending")
        try FileManager.default.createDirectory(at: pending, withIntermediateDirectories: true)
        try Data("not json".utf8).write(to: pending.appending(path: "broken.json"))

        #expect(try queue.pending().isEmpty)
        #expect(try queue.rejected.names() == ["broken"])
        #expect(try queue.store.names().isEmpty)
    }
}
