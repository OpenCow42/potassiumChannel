import Foundation

extension MailFolder {
    /// The opaque folder identifier used by mailbox API routes.
    public var id: String? { string(for: "id") }

    /// The folder's display name.
    public var name: String? { string(for: "name") }

    /// The mailbox-relative folder path, including any parents.
    public var path: String? { string(for: "path") }

    /// The system role, when the folder has an assigned role.
    public var role: String? { string(for: "role") }

    /// The mailbox hierarchy delimiter returned by the API.
    public var separator: String? { string(for: "separator") }

    /// The total number of messages, when returned by the API.
    public var totalCount: Int? { count(for: "total_count", camelCaseKey: "totalCount") }

    /// The number of unread messages, when returned by the API.
    public var unreadCount: Int? { count(for: "unread_count", camelCaseKey: "unreadCount") }

    /// A folder used solely as a placeholder for part of the hierarchy.
    public var isFake: Bool { values["is_fake"] == .bool(true) || values["isFake"] == .bool(true) }

    /// Child folders supplied by the mailbox hierarchy.
    public var children: [MailFolder] {
        guard case let .array(children) = values["children"] else { return [] }
        return children.compactMap { child in
            guard case let .object(values) = child else { return nil }
            return MailFolder(values: values)
        }
    }

    /// Reads a nonempty string field from the raw folder payload.
    private func string(for key: String) -> String? {
        guard case let .string(value) = values[key], !value.isEmpty else { return nil }
        return value
    }

    /// Reads a nonnegative integer count from the raw folder payload.
    private func count(for key: String, camelCaseKey: String) -> Int? {
        guard case let .number(value) = values[key] ?? values[camelCaseKey],
              value >= 0 else { return nil }
        return Int(exactly: value)
    }
}
