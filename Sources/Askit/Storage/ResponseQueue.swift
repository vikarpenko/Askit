import Foundation

struct ResponseQueue: Sendable {

    let store: JSONStore
    let rejected: JSONStore

    init(directory: URL) {
        store = JSONStore(directory: directory.appending(path: "pending"))
        rejected = JSONStore(directory: directory.appending(path: "rejected"))
    }

    func add(_ response: Response) throws {
        try store.save(response, as: response.id.uuidString)
    }

    func remove(_ id: UUID) throws {
        try store.delete(id.uuidString)
    }

    func reject(_ response: Response) throws {
        try rejected.save(response, as: response.id.uuidString)
        try remove(response.id)
    }

    func pending() throws -> [Response] {
        var responses: [Response] = []

        for name in try store.names() {
            do {
                if let response = try store.load(Response.self, from: name) {
                    responses.append(response)
                }
            } catch is DecodingError {
                do {
                    try store.move(name, to: rejected)
                } catch {
                    print("Could not move \(name) to rejected: \(error)")
                }
            }
        }

        return responses.sorted { $0.submittedAt < $1.submittedAt }
    }

    func rejectedResponses() throws -> [Response] {
        try rejected.names().compactMap { name in
            try? rejected.load(Response.self, from: name)
        }
    }
}
