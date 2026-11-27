import Foundation

/// Stores each value as a JSON file in `directory`.
struct JSONStore: Sendable {

    let directory: URL

    func save<Value: Encodable>(_ value: Value, as name: String) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = .sortedKeys

        try encoder.encode(value).write(to: url(for: name), options: .atomic)
    }

    func load<Value: Decodable>(_ type: Value.Type, from name: String) throws -> Value? {
        let url = url(for: name)
        guard FileManager.default.fileExists(atPath: url.path) else {
            return nil
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(type, from: Data(contentsOf: url))
    }

    func delete(_ name: String) throws {
        let url = url(for: name)
        guard FileManager.default.fileExists(atPath: url.path) else {
            return
        }
        try FileManager.default.removeItem(at: url)
    }

    func names() throws -> [String] {
        guard FileManager.default.fileExists(atPath: directory.path) else {
            return []
        }

        return try FileManager.default.contentsOfDirectory(atPath: directory.path)
            .filter { $0.hasSuffix(".json") }
            .compactMap { String($0.dropLast(".json".count)).removingPercentEncoding }
    }

    func move(_ name: String, to other: JSONStore) throws {
        try FileManager.default.createDirectory(at: other.directory, withIntermediateDirectories: true)
        try FileManager.default.moveItem(at: url(for: name), to: other.url(for: name))
    }

    private func url(for name: String) -> URL {
        let safeName = name.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? name
        return directory.appending(path: safeName + ".json")
    }
}
