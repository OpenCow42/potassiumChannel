import Foundation

/// Mailbox-wide filtering configuration in server execution order.
public struct MailboxFilterConfiguration: Codable, Equatable, Sendable {
    /// Whether advanced scripts are unavailable for this mailbox.
    public let preventScript: Bool
    /// Whether advanced Sieve scripts are currently in use.
    public let useScripts: Bool
    /// Advanced Sieve scripts available on this mailbox.
    public let scripts: [MailSieveScript]
    /// Standard rules in server execution order.
    public let filters: [MailFilterRule]
    /// The Sieve source reported for the mailbox configuration.
    public let script: String
    /// Standard filter templates available on this mailbox.
    public let templates: [MailFilterTemplate]
}

/// A standard rule returned by the mailbox filtering API.
public struct MailFilterRule: Codable, Equatable, Sendable {
    /// The name used to identify the rule in subsequent requests.
    public let name: String
    /// Whether the rule is enabled.
    public let isEnabled: Bool
    /// Whether all conditions must match. When false, any condition can match.
    public let hasAllOf: Bool
    /// Conditions applied to incoming messages.
    public let conditions: [MailFilterCondition]
    /// Actions in execution order.
    public let actions: [MailFilterAction]
    /// The identifier of the template used for the rule, when present.
    public let templateId: Int?
}

/// A template available to the mailbox for standard rules.
public struct MailFilterTemplate: Codable, Equatable, Sendable {
    /// The template identifier accepted in a filter payload.
    public let id: Int
    /// The template's name.
    public let name: String
    /// Whether all template conditions must match.
    public let hasAllConditions: Bool
    /// The template's conditions.
    public let conditions: [MailFilterCondition]
    /// The template's actions.
    public let actions: [MailFilterAction]
    /// Whether the template is visible.
    public let isVisible: Bool
}

/// A comparison against one incoming message property.
public struct MailFilterCondition: Codable, Equatable, Sendable {
    /// The API property name, such as `from`, `reply-to`, or `size`.
    public let property: String
    /// The unquoted comparison operator, such as `contains` or `over`.
    public let comparisonOperator: String
    /// The value to match.
    public let value: String

    private enum CodingKeys: String, CodingKey {
        case property, value
        case comparisonOperator = "operator"
    }

    /// Creates a comparison against a message property.
    public init(property: String, comparisonOperator: String, value: String) {
        self.property = property
        self.comparisonOperator = comparisonOperator
        self.value = value
    }
}

/// An action returned for a standard mailbox filtering rule.
public struct MailFilterAction: Codable, Equatable, Sendable {
    /// The API action type, such as `move` or `flag_seen`.
    public let type: String
    /// The server-provided action value.
    public let value: MailFilterActionValue?
    /// The folder to create for a move action, if reported.
    public let createAFolder: String?

    private enum CodingKeys: String, CodingKey {
        case type, value, createAFolder
    }

    /// Decodes action values while preserving an explicit JSON null.
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        type = try container.decode(String.self, forKey: .type)
        value = container.contains(.value) ? try container.decode(MailFilterActionValue.self, forKey: .value) : nil
        createAFolder = try container.decodeIfPresent(String.self, forKey: .createAFolder)
    }
}

/// The string, array, or null returned as the value of a filter action.
public enum MailFilterActionValue: Codable, Equatable, Sendable {
    /// A folder or address associated with the action.
    case string(String)
    /// Values associated with the action when the server returns an array.
    case array([MailJSONValue])
    /// An action with an explicit null value.
    case null

    /// Decodes any of the action value forms returned by the API.
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self = .null
        } else if let value = try? container.decode(String.self) {
            self = .string(value)
        } else {
            self = .array(try container.decode([MailJSONValue].self))
        }
    }

    /// Encodes the value as its original JSON type.
    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case let .string(value):
            try container.encode(value)
        case let .array(value):
            try container.encode(value)
        case .null:
            try container.encodeNil()
        }
    }
}

/// A named Sieve script returned by the mailbox filtering API.
public struct MailSieveScript: Codable, Equatable, Sendable {
    /// The name used to identify the script in subsequent requests.
    public let name: String
    /// Whether the script is enabled.
    public let isEnabled: Bool
    /// The complete Sieve source.
    public let content: String

    private enum CodingKeys: String, CodingKey {
        case name, content, isEnabled
    }

    /// Decodes the activation state from a JSON boolean or the documented string form.
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        name = try container.decode(String.self, forKey: .name)
        content = try container.decode(String.self, forKey: .content)
        if let value = try? container.decode(Bool.self, forKey: .isEnabled) {
            isEnabled = value
            return
        }

        let value = try container.decode(String.self, forKey: .isEnabled)
        switch value.lowercased() {
        case "true", "1":
            isEnabled = true
        case "false", "0":
            isEnabled = false
        default:
            throw DecodingError.dataCorruptedError(
                forKey: .isEnabled, in: container, debugDescription: "Invalid Sieve script activation state"
            )
        }
    }
}
