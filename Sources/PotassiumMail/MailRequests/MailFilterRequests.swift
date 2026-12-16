import Foundation
import PotassiumChannelCore

extension MailRequests {
    /// Creates a request that lists the folder names the filtering API accepts.
    public static func listMailboxFilterFolders(
        mailHostingId: Int,
        mailboxName: String
    ) throws -> APIRequest<InfomaniakResponse<MailboxFilterFolders>> {
        let path = try filteringSettingsPath(mailHostingId: mailHostingId, mailboxName: mailboxName)
        return APIRequest(method: .get, path: path + "/folders")
    }

    /// Creates a request that lists standard rules, advanced scripts, and the active filtering mode.
    public static func listMailboxFilters(
        mailHostingId: Int,
        mailboxName: String
    ) throws -> APIRequest<InfomaniakResponse<MailboxFilterConfiguration>> {
        let path = try filteringSettingsPath(mailHostingId: mailHostingId, mailboxName: mailboxName)
        return APIRequest(method: .get, path: path + "/filters")
    }

    /// Creates a request that adds one standard rule.
    public static func createMailboxFilter(
        mailHostingId: Int,
        mailboxName: String,
        payload: MailFilterPayload
    ) throws -> APIRequest<InfomaniakResponse<Bool>> {
        let path = try filteringSettingsPath(mailHostingId: mailHostingId, mailboxName: mailboxName)
        let body = try JSONEncoder().encode(payload)
        return APIRequest(method: .post, path: path + "/filters", body: body)
    }

    /// Creates a request that updates the standard rule identified by its previous name.
    public static func updateMailboxFilter(
        mailHostingId: Int,
        mailboxName: String,
        oldName: String,
        payload: MailFilterPayload
    ) throws -> APIRequest<InfomaniakResponse<Bool>> {
        let path = try filteringSettingsPath(mailHostingId: mailHostingId, mailboxName: mailboxName)
        let body = try JSONEncoder().encode(MailFilterUpdateBody(oldName: oldName, payload: payload))
        return APIRequest(method: .patch, path: path + "/filters", body: body)
    }

    /// Creates a request that deletes one named standard rule.
    public static func deleteMailboxFilter(
        mailHostingId: Int,
        mailboxName: String,
        name: String
    ) throws -> APIRequest<InfomaniakResponse<Bool>> {
        let path = try filteringSettingsPath(mailHostingId: mailHostingId, mailboxName: mailboxName)
        return APIRequest(
            method: .delete,
            path: path + "/filters",
            queryParameters: [QueryParameter(name: "name", value: .string(name))],
            encodeLiteralQueryPlus: true
        )
    }

    /// Creates a request that enables or disables one standard rule.
    public static func setMailboxFilterActivation(
        mailHostingId: Int,
        mailboxName: String,
        name: String,
        isEnabled: Bool
    ) throws -> APIRequest<InfomaniakResponse<Bool>> {
        let path = try filteringSettingsPath(mailHostingId: mailHostingId, mailboxName: mailboxName)
        let body = try JSONEncoder().encode(MailFilterActivationBody(name: name, isEnabled: isEnabled))
        return APIRequest(method: .put, path: path + "/filters/set_activation", body: body)
    }

    /// Creates a request that sets the execution order using the complete list of standard rule names.
    public static func reorderMailboxFilters(
        mailHostingId: Int,
        mailboxName: String,
        order: [String]
    ) throws -> APIRequest<InfomaniakResponse<Bool>> {
        struct Body: Encodable {
            let order: [String]
        }
        let path = try filteringSettingsPath(mailHostingId: mailHostingId, mailboxName: mailboxName)
        let body = try JSONEncoder().encode(Body(order: order))
        return APIRequest(method: .put, path: path + "/filters/reorder", body: body)
    }

    /// Creates a request that adds one advanced Sieve script.
    public static func createMailboxSieveScript(
        mailHostingId: Int,
        mailboxName: String,
        payload: MailSieveScriptPayload
    ) throws -> APIRequest<InfomaniakResponse<Bool>> {
        let path = try filteringSettingsPath(mailHostingId: mailHostingId, mailboxName: mailboxName)
        let body = try JSONEncoder().encode(payload)
        return APIRequest(method: .post, path: path + "/filters/scripts", body: body)
    }

    /// Creates a request that updates the advanced Sieve script identified by its previous name.
    public static func updateMailboxSieveScript(
        mailHostingId: Int,
        mailboxName: String,
        oldName: String,
        payload: MailSieveScriptPayload
    ) throws -> APIRequest<InfomaniakResponse<Bool>> {
        let path = try filteringSettingsPath(mailHostingId: mailHostingId, mailboxName: mailboxName)
        let body = try JSONEncoder().encode(MailFilterUpdateBody(oldName: oldName, payload: payload))
        return APIRequest(method: .patch, path: path + "/filters/scripts", body: body)
    }

    /// Creates a request that deletes one named advanced Sieve script.
    public static func deleteMailboxSieveScript(
        mailHostingId: Int,
        mailboxName: String,
        name: String
    ) throws -> APIRequest<InfomaniakResponse<Bool>> {
        let path = try filteringSettingsPath(mailHostingId: mailHostingId, mailboxName: mailboxName)
        return APIRequest(
            method: .delete,
            path: path + "/filters/scripts",
            queryParameters: [QueryParameter(name: "name", value: .string(name))],
            encodeLiteralQueryPlus: true
        )
    }

    /// Creates a request that enables or disables one advanced Sieve script.
    public static func setMailboxSieveScriptActivation(
        mailHostingId: Int,
        mailboxName: String,
        name: String,
        isEnabled: Bool
    ) throws -> APIRequest<InfomaniakResponse<Bool>> {
        let path = try filteringSettingsPath(mailHostingId: mailHostingId, mailboxName: mailboxName)
        let body = try JSONEncoder().encode(MailFilterActivationBody(name: name, isEnabled: isEnabled))
        return APIRequest(method: .put, path: path + "/filters/scripts/set_activation", body: body)
    }

    /// Builds the settings path for a mailbox linked to the authenticated user.
    private static func filteringSettingsPath(mailHostingId: Int, mailboxName: String) throws -> String {
        guard mailHostingId > 0 else {
            throw MailOrganizationRequestError.invalidMailHostingId
        }
        let mailbox = try mailOrganizationPathComponent(mailboxName, argument: "mailboxName")
        return "/1/mail_hostings/\(mailHostingId)/mailboxes/\(mailbox)/auth"
    }
}

/// A rule or script update with the current name alongside the replacement fields.
private struct MailFilterUpdateBody<Payload: Encodable>: Encodable {
    let oldName: String
    let payload: Payload

    private enum CodingKeys: String, CodingKey {
        case oldName = "old_name"
    }

    func encode(to encoder: Encoder) throws {
        try payload.encode(to: encoder)
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(oldName, forKey: .oldName)
    }
}

/// An activation change for one named rule or script.
private struct MailFilterActivationBody: Encodable {
    let name: String
    let isEnabled: Bool

    private enum CodingKeys: String, CodingKey {
        case name
        case isEnabled = "is_enabled"
    }
}
