import Foundation

public enum LocalizedText: Hashable, Sendable {
    case single(String)
    case localized([String: String])

    public func text(for language: String, defaultLanguage: String) -> String {
        switch self {
        case .single(let text):
            return text

        case .localized(let texts):
            return texts[language] ?? texts[defaultLanguage] ?? texts.values.first ?? ""
        }
    }
}

extension LocalizedText: Codable {

    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()

        if let text = try? container.decode(String.self) {
            self = .single(text)
        } else {
            self = .localized(try container.decode([String: String].self))
        }
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()

        switch self {
        case .single(let text): try container.encode(text)
        case .localized(let texts): try container.encode(texts)
        }
    }
}
