import Foundation

/// A rule action accepted by the create and update endpoints.
public struct MailFilterActionInput: Encodable, Equatable, Sendable {
    public let type: String
    public let value: String?
    public let createAFolder: String?

    private let includeNullValue: Bool
    private let includeNullCreateAFolder: Bool

    public init(
        type: String,
        value: String? = nil,
        createAFolder: String? = nil,
        includeNullValue: Bool = false,
        includeNullCreateAFolder: Bool = false
    ) {
        self.type = type
        self.value = value
        self.createAFolder = createAFolder
        self.includeNullValue = includeNullValue
        self.includeNullCreateAFolder = includeNullCreateAFolder
    }

    private enum CodingKeys: String, CodingKey {
        case type, value
        case createAFolder = "create_a_folder"
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(type, forKey: .type)
        if includeNullValue {
            try container.encode(value, forKey: .value)
        } else {
            try container.encodeIfPresent(value, forKey: .value)
        }
        if includeNullCreateAFolder {
            try container.encode(createAFolder, forKey: .createAFolder)
        } else {
            try container.encodeIfPresent(createAFolder, forKey: .createAFolder)
        }
    }
}

/// A complete standard rule definition accepted by the create and update endpoints.
public struct MailFilterInput: Encodable, Equatable, Sendable {
    public let name: String
    public let isEnabled: Bool
    public let hasAllOf: Bool
    public let conditions: [MailFilterCondition]?
    public let actions: [MailFilterActionInput]?
    public let templateId: Int?

    private let includeNullTemplateId: Bool

    public init(
        name: String,
        isEnabled: Bool,
        hasAllOf: Bool,
        conditions: [MailFilterCondition]? = nil,
        actions: [MailFilterActionInput]? = nil,
        templateId: Int? = nil,
        includeNullTemplateId: Bool = false
    ) {
        self.name = name
        self.isEnabled = isEnabled
        self.hasAllOf = hasAllOf
        self.conditions = conditions
        self.actions = actions
        self.templateId = templateId
        self.includeNullTemplateId = includeNullTemplateId
    }

    private enum CodingKeys: String, CodingKey {
        case name, conditions, actions
        case isEnabled = "is_enabled"
        case hasAllOf = "has_all_of"
        case templateId = "template_id"
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        try container.encode(isEnabled, forKey: .isEnabled)
        try container.encode(hasAllOf, forKey: .hasAllOf)
        try container.encodeIfPresent(conditions, forKey: .conditions)
        try container.encodeIfPresent(actions, forKey: .actions)
        if includeNullTemplateId {
            try container.encode(templateId, forKey: .templateId)
        } else {
            try container.encodeIfPresent(templateId, forKey: .templateId)
        }
    }
}

/// An existing rule name and its replacement definition.
public struct MailFilterUpdate: Encodable, Equatable, Sendable {
    public let oldName: String
    public let filter: MailFilterInput

    public init(oldName: String, filter: MailFilterInput) {
        self.oldName = oldName
        self.filter = filter
    }

    private enum CodingKeys: String, CodingKey {
        case oldName = "old_name"
    }

    public func encode(to encoder: Encoder) throws {
        try filter.encode(to: encoder)
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(oldName, forKey: .oldName)
    }
}

/// A new advanced Sieve script.
public struct MailFilterScriptCreate: Encodable, Equatable, Sendable {
    public let name: String
    public let content: String
    public let isEnabled: Bool?

    public init(name: String, content: String, isEnabled: Bool? = nil) {
        self.name = name
        self.content = content
        self.isEnabled = isEnabled
    }

    private enum CodingKeys: String, CodingKey {
        case name, content
        case isEnabled = "is_enabled"
    }
}

/// An existing script name and its replacement settings and content.
public struct MailFilterScriptUpdate: Encodable, Equatable, Sendable {
    public let oldName: String
    public let name: String
    public let content: String
    public let isEnabled: Bool

    public init(oldName: String, name: String, content: String, isEnabled: Bool) {
        self.oldName = oldName
        self.name = name
        self.content = content
        self.isEnabled = isEnabled
    }

    private enum CodingKeys: String, CodingKey {
        case name, content
        case oldName = "old_name"
        case isEnabled = "is_enabled"
    }
}
