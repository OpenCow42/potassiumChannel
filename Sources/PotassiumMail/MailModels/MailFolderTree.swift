/// A mailbox folder and its descendants from the Mail application API.
public struct MailFolderNode: Codable, Equatable, Sendable {
    /// Opaque folder identifier used by folder operations.
    public let id: String
    /// Full path on the mailbox server.
    public let path: String
    /// Name of the folder within its parent.
    public let name: String
    /// Server-defined role, when the folder has one.
    public let role: String?
    /// Number of messages in the folder.
    public let totalCount: Int
    /// Whether this node represents a synthetic folder.
    public let isFake: Bool
    /// Mailbox hierarchy separator.
    public let separator: String
    /// Direct child folders in server order.
    public let children: [MailFolderNode]
    /// Number of unread messages.
    public let unreadCount: Int
    /// Number of threads in the folder.
    public let threadCount: Int
    /// Whether the folder is collapsed in the Mail application.
    public let isCollapsed: Bool
    /// Whether the folder is a favorite in the Mail application.
    public let isFavorite: Bool
}

/// The folders and special-folder mappings available through the mailbox settings API.
public struct MailboxFilterFolders: Codable, Equatable, Sendable {
    /// Available folders in the name format accepted by filtering rules.
    public let folders: [MailboxFilterFolder]
    /// The mailbox's configured archive folder.
    public let archivesFolder: String?
    /// The mailbox's configured folder for commercial messages.
    public let commercialsFolder: String?
    /// The mailbox's configured drafts folder.
    public let draftFolder: String?
    /// The mailbox's configured sent folder.
    public let sentFolder: String?
    /// The mailbox's configured folder for social network messages.
    public let socialNetworksFolder: String?
    /// The mailbox's configured spam folder.
    public let spamFolder: String?
    /// The mailbox's configured trash folder.
    public let trashFolder: String?
}

/// A mailbox folder reference that can be used in a filtering rule.
public struct MailboxFilterFolder: Codable, Equatable, Sendable {
    /// The server's full folder name.
    public let name: String
}
