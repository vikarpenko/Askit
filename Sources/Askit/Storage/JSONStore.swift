import Foundation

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
        guard let data = try? Data(contentsOf: url(for: name)) else {
            return nil
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(type, from: data)
    }

    func delete(_ name: String) throws {
        try FileManager.default.removeItem(at: url(for: name))
    }

    func names() throws -> [String] {
        guard FileManager.default.fileExists(atPath: directory.path) else {
            return []
        }

        let files = try FileManager.default.contentsOfDirectory(atPath: directory.path)
        var names: [String] = []

        for file in files {
            guard file.hasSuffix(".json") else { continue }
            names.append(String(file.dropLast(".json".count)))
        }
        return names
    }

    private func url(for name: String) -> URL {
        return directory.appendingPathComponent(name + ".json")
    }
}
