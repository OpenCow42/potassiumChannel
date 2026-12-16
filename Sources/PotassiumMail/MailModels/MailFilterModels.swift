import Foundation

/// The mailbox's standard rules, advanced scripts, and service templates.
public struct MailFilterConfiguration: Codable, Equatable, Sendable {
    /// Whether this mailbox is prevented from using advanced scripts.
    public let preventScript: Bool?
    /// Whether advanced scripts are in use.
    public let useScripts: Bool?
    public let scripts: [MailFilterScript]?
    public let filters: [MailFilter]?
    /// The script generated for the mailbox's current configuration.
    public let script: String?
    public let templates: [MailFilterTemplate]?
    public let additionalFields: [String: MailJSONValue]

    private let fields: [String: MailJSONValue]

    public init(from decoder: Decoder) throws {
        let response = try MailFilterResponseFields(decoder)
        fields = response.values
        preventScript = response.flag("prevent_script")
        useScripts = response.flag("use_scripts")
        scripts = try response.optional([MailFilterScript].self, "scripts")
        filters = try response.optional([MailFilter].self, "filters")
        script = try response.optional(String.self, "script")
        templates = try response.optional([MailFilterTemplate].self, "templates")
        additionalFields = response.additional(
            excluding: ["scripts", "filters", "script", "templates"],
            flags: ["prevent_script", "use_scripts"]
        )
    }

    public func encode(to encoder: Encoder) throws {
        try fields.encode(to: encoder)
    }
}

/// A standard mailbox rule as returned by the API.
public struct MailFilter: Codable, Equatable, Sendable {
    public let name: String
    public let isEnabled: Bool?
    public let hasAllOf: Bool?
    public let conditions: [MailFilterCondition]?
    public let actions: [MailFilterAction]?
    public let templateId: Int?
    public let additionalFields: [String: MailJSONValue]

    private let fields: [String: MailJSONValue]

    public init(from decoder: Decoder) throws {
        let response = try MailFilterResponseFields(decoder)
        fields = response.values
        name = try response.required(String.self, "name")
        isEnabled = response.flag("is_enabled")
        hasAllOf = response.flag("has_all_of")
        conditions = try response.optional([MailFilterCondition].self, "conditions")
        actions = try response.optional([MailFilterAction].self, "actions")
        templateId = try response.optional(Int.self, "template_id")
        additionalFields = response.additional(
            excluding: ["name", "conditions", "actions", "template_id"],
            flags: ["is_enabled", "has_all_of"]
        )
    }

    public func encode(to encoder: Encoder) throws {
        try fields.encode(to: encoder)
    }
}

/// A service-defined rule template.
public struct MailFilterTemplate: Codable, Equatable, Sendable {
    public let id: Int
    public let name: String
    public let hasAllConditions: Bool?
    public let isVisible: Bool?
    public let conditions: [MailFilterCondition]?
    public let actions: [MailFilterAction]?
    public let additionalFields: [String: MailJSONValue]

    private let fields: [String: MailJSONValue]

    public init(from decoder: Decoder) throws {
        let response = try MailFilterResponseFields(decoder)
        fields = response.values
        id = try response.required(Int.self, "id")
        name = try response.required(String.self, "name")
        hasAllConditions = response.flag("has_all_conditions")
        isVisible = response.flag("is_visible")
        conditions = try response.optional([MailFilterCondition].self, "conditions")
        actions = try response.optional([MailFilterAction].self, "actions")
        additionalFields = response.additional(
            excluding: ["id", "name", "conditions", "actions"],
            flags: ["has_all_conditions", "is_visible"]
        )
    }

    public func encode(to encoder: Encoder) throws {
        try fields.encode(to: encoder)
    }
}

/// A condition's message property, operator, and comparison value.
public struct MailFilterCondition: Codable, Equatable, Sendable {
    public let property: String
    public let `operator`: String
    public let value: String
    public let additionalFields: [String: MailJSONValue]

    private let fields: [String: MailJSONValue]

    public init(property: String, operator: String, value: String) {
        self.property = property
        self.operator = `operator`
        self.value = value
        additionalFields = [:]
        fields = ["property": .string(property), "operator": .string(`operator`), "value": .string(value)]
    }

    public init(from decoder: Decoder) throws {
        let response = try MailFilterResponseFields(decoder)
        fields = response.values
        property = try response.required(String.self, "property")
        `operator` = try response.required(String.self, "operator")
        value = try response.required(String.self, "value")
        additionalFields = response.additional(excluding: ["property", "operator", "value"])
    }

    public func encode(to encoder: Encoder) throws {
        try fields.encode(to: encoder)
    }
}

/// A returned rule action. Its value retains the API's JSON shape, including explicit null.
public struct MailFilterAction: Codable, Equatable, Sendable {
    public let type: String
    public let value: MailJSONValue?
    public let createAFolder: String?
    public let additionalFields: [String: MailJSONValue]

    private let fields: [String: MailJSONValue]

    public init(type: String, value: MailJSONValue? = nil, createAFolder: String? = nil) {
        self.type = type
        self.value = value
        self.createAFolder = createAFolder
        additionalFields = [:]

        var fields: [String: MailJSONValue] = ["type": .string(type)]
        fields["value"] = value
        fields["create_a_folder"] = createAFolder.map(MailJSONValue.string)
        self.fields = fields
    }

    public init(from decoder: Decoder) throws {
        let response = try MailFilterResponseFields(decoder)
        fields = response.values
        type = try response.required(String.self, "type")
        value = fields["value"]
        createAFolder = try response.optional(String.self, "create_a_folder")
        additionalFields = response.additional(excluding: ["type", "value", "create_a_folder"])
    }

    public func encode(to encoder: Encoder) throws {
        try fields.encode(to: encoder)
    }
}

/// An advanced mailbox Sieve script as returned by the filter listing.
public struct MailFilterScript: Codable, Equatable, Sendable {
    public let name: String
    public let content: String
    public let isEnabled: Bool?
    public let additionalFields: [String: MailJSONValue]

    private let fields: [String: MailJSONValue]

    public init(from decoder: Decoder) throws {
        let response = try MailFilterResponseFields(decoder)
        fields = response.values
        name = try response.required(String.self, "name")
        content = try response.required(String.self, "content")
        isEnabled = response.flag("is_enabled")
        additionalFields = response.additional(excluding: ["name", "content"], flags: ["is_enabled"])
    }

    public func encode(to encoder: Encoder) throws {
        try fields.encode(to: encoder)
    }
}

/// Mailbox folder names used to validate filter destinations and special-folder settings.
public struct MailFilterFolders: Codable, Equatable, Sendable {
    public let folders: [MailFilterFolder]?
    public let draftFolder: String?
    public let trashFolder: String?
    public let sentFolder: String?
    public let spamFolder: String?
    public let archivesFolder: String?
    public let commercialsFolder: String?
    public let socialNetworksFolder: String?
    public let additionalFields: [String: MailJSONValue]

    private let fields: [String: MailJSONValue]

    public init(from decoder: Decoder) throws {
        let response = try MailFilterResponseFields(decoder)
        fields = response.values
        folders = try response.optional([MailFilterFolder].self, "folders")
        draftFolder = try response.optional(String.self, "draft_folder")
        trashFolder = try response.optional(String.self, "trash_folder")
        sentFolder = try response.optional(String.self, "sent_folder")
        spamFolder = try response.optional(String.self, "spam_folder")
        archivesFolder = try response.optional(String.self, "archives_folder")
        commercialsFolder = try response.optional(String.self, "commercials_folder")
        socialNetworksFolder = try response.optional(String.self, "social_networks_folder")
        additionalFields = response.additional(excluding: [
            "folders", "draft_folder", "trash_folder", "sent_folder", "spam_folder",
            "archives_folder", "commercials_folder", "social_networks_folder",
        ])
    }

    public func encode(to encoder: Encoder) throws {
        try fields.encode(to: encoder)
    }
}

/// One mailbox folder as returned by the hosting API.
public struct MailFilterFolder: Codable, Equatable, Sendable {
    public let name: String
    public let additionalFields: [String: MailJSONValue]

    private let fields: [String: MailJSONValue]

    public init(from decoder: Decoder) throws {
        let response = try MailFilterResponseFields(decoder)
        fields = response.values
        name = try response.required(String.self, "name")
        additionalFields = response.additional(excluding: ["name"])
    }

    public func encode(to encoder: Encoder) throws {
        try fields.encode(to: encoder)
    }
}

private struct MailFilterResponseFields {
    let values: [String: MailJSONValue]
    private let container: KeyedDecodingContainer<Field>

    init(_ decoder: Decoder) throws {
        // Dictionary decoding preserves raw field names under the SDK's snake-case decoder.
        values = try decoder.singleValueContainer().decode([String: MailJSONValue].self)
        container = try decoder.container(keyedBy: Field.self)
    }

    func required<Value: Decodable>(_ type: Value.Type, _ name: String) throws -> Value {
        try container.decode(type, forKey: key(for: name))
    }

    func optional<Value: Decodable>(_ type: Value.Type, _ name: String) throws -> Value? {
        try container.decodeIfPresent(type, forKey: key(for: name))
    }

    func flag(_ name: String) -> Bool? {
        switch values[name] {
        case let .bool(value):
            return value
        case let .string(value):
            switch value.lowercased() {
            case "true", "1": return true
            case "false", "0": return false
            default: return nil
            }
        default:
            return nil
        }
    }

    func additional(excluding known: Set<String>, flags: Set<String> = []) -> [String: MailJSONValue] {
        values.filter { name, value in
            !known.contains(name) && (!flags.contains(name) || (value != .null && flag(name) == nil))
        }
    }

    private func key(for name: String) -> Field {
        let wireKey = Field(stringValue: name)
        if container.contains(wireKey) {
            return wireKey
        }

        // Accept both the standard SDK decoder and a JSONDecoder with default settings.
        let parts = name.split(separator: "_")
        let converted = (parts.first.map(String.init) ?? "") + parts.dropFirst().map {
            $0.prefix(1).uppercased() + $0.dropFirst()
        }.joined()
        return Field(stringValue: converted)
    }

    private struct Field: CodingKey {
        let stringValue: String
        var intValue: Int? { nil }
        init(stringValue: String) { self.stringValue = stringValue }
        init?(intValue: Int) { nil }
    }
}
