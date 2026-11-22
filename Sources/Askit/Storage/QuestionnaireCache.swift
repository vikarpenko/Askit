import Foundation

struct QuestionnaireCache: Sendable {

    let store: JSONStore

    func save(_ questionnaire: Questionnaire) throws {
        try store.save(questionnaire, as: "\(questionnaire.id)-\(questionnaire.version)")
    }

    func questionnaire(id: String, version: Int) throws -> Questionnaire? {
        return try store.load(Questionnaire.self, from: "\(id)-\(version)")
    }

    func latest(id: String) throws -> Questionnaire? {
        let versions = try store.names().compactMap { name -> Int? in
            guard name.hasPrefix("\(id)-") else { return nil }
            return Int(name.dropFirst(id.count + 1))
        }

        guard let version = versions.max() else {
            return nil
        }

        return try questionnaire(id: id, version: version)
    }
}
