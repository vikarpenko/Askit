import Foundation

public struct SchemaIssue: Equatable {
    public let message: String

    public init(_ message: String) {
        self.message = message
    }
}
