import Foundation

/// A group of questions shown together.
public struct QuestionnaireSection: Codable, Hashable, Identifiable, Sendable {

    /// The unique section identifier.
    public let id: String

    /// The section title.
    public let title: LocalizedText

    /// Optional text shown under the title.
    public let description: LocalizedText?

    /// The condition that must be true to show the section.
    public let showIf: Condition?

    /// The questions in display order.
    public let questions: [Question]
}
