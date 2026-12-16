/// An action accepted when creating or updating a standard rule.
public struct MailFilterActionPayload: Codable, Equatable, Sendable {
    /// The API action type, such as `move`, `forward`, or `stop`.
    public let type: String
    /// A destination folder or forwarding address when the action takes a value.
    public let value: String?
    /// The new folder name when the move action should create its destination.
    public let createAFolder: String?

    private enum CodingKeys: String, CodingKey {
        case type, value
        case createAFolder = "create_a_folder"
    }

    /// Creates an action with an optional destination or new folder.
    public init(type: String, value: String? = nil, createAFolder: String? = nil) {
        self.type = type
        self.value = value
        self.createAFolder = createAFolder
    }
}

/// The fields accepted when creating or updating a standard rule.
public struct MailFilterPayload: Codable, Equatable, Sendable {
    /// The rule name to write.
    public let name: String
    /// Whether the rule is enabled.
    public let isEnabled: Bool
    /// Whether the rule requires all conditions to match.
    public let hasAllOf: Bool
    /// The conditions to write, when supplied.
    public let conditions: [MailFilterCondition]?
    /// The actions to write in execution order, when supplied.
    public let actions: [MailFilterActionPayload]?
    /// The template to use, when supplied.
    public let templateId: Int?

    private enum CodingKeys: String, CodingKey {
        case name, conditions, actions
        case isEnabled = "is_enabled"
        case hasAllOf = "has_all_of"
        case templateId = "template_id"
    }

    /// Creates the common body fields for adding or updating a rule.
    public init(
        name: String,
        isEnabled: Bool,
        hasAllOf: Bool,
        conditions: [MailFilterCondition]? = nil,
        actions: [MailFilterActionPayload]? = nil,
        templateId: Int? = nil
    ) {
        self.name = name
        self.isEnabled = isEnabled
        self.hasAllOf = hasAllOf
        self.conditions = conditions
        self.actions = actions
        self.templateId = templateId
    }
}

/// The fields accepted when creating or updating an advanced Sieve script.
public struct MailSieveScriptPayload: Codable, Equatable, Sendable {
    /// The script name to write.
    public let name: String
    /// The complete Sieve source.
    public let content: String
    /// Whether the script is enabled.
    public let isEnabled: Bool

    private enum CodingKeys: String, CodingKey {
        case name, content
        case isEnabled = "is_enabled"
    }

    /// Creates a Sieve script body, defaulting to disabled.
    public init(name: String, content: String, isEnabled: Bool = false) {
        self.name = name
        self.content = content
        self.isEnabled = isEnabled
    }
}
