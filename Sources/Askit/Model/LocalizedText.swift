import Foundation

/// Text that is either the same in all languages or translated per language.
///
/// Decoded from a string (`"Name"`) or a language map (`{"uk": "Ім'я", "en": "Name"}`).
public enum LocalizedText: Hashable, Sendable {

    /// The same text for all languages.
    case single(String)

    /// Translations by language code.
    case localized([String: String])

    /// Returns text in the preferred language, falling back to the default language.
    ///
    /// - Parameters:
    ///   - language: The preferred language code.
    ///   - defaultLanguage: The language used when no translation exists.
    /// - Returns: The translated text, or an empty string if there is none.
    public func text(for language: String, defaultLanguage: String) -> String {
        switch self {
        case .single(let text):
            return text

        case .localized(let texts):
            return texts[language] ?? texts[defaultLanguage] ?? ""
        }
    }
}

extension LocalizedText {
    /// Checks whether a translation exists for the given language.
    func hasTranslation(for language: String) -> Bool {
        switch self {
        case .localized(let texts): texts[language] != nil
        default: false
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
