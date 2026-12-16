import Foundation

/// A path validation error for Mail folder and filtering requests.
public enum MailOrganizationRequestError: Error, Equatable, Sendable {
    /// The named argument cannot be used as one path component.
    case invalidPathComponent(String)
    /// The mail hosting identifier must be positive.
    case invalidMailHostingId
}

/// Builds a path component without accepting separators, escapes, or traversal syntax.
func mailOrganizationPathComponent(_ value: String, argument: String) throws -> String {
    let unsafeCharacters = CharacterSet(charactersIn: "/\\%?#;").union(.controlCharacters)
    guard !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
          value != ".", value != "..",
          value.rangeOfCharacter(from: unsafeCharacters) == nil
    else {
        throw MailOrganizationRequestError.invalidPathComponent(argument)
    }

    return value
}
