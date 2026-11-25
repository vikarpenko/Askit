import Foundation

/// A reusable list of choices for choice questions.
///
/// Questions refer to a list by its ``id``, so one list can be shared by several questions.
public struct ChoiceList: Codable, Hashable, Identifiable, Sendable {

    /// The unique list identifier.
    public let id: String

    /// The choices in display order.
    public let choices: [Choice]
}
