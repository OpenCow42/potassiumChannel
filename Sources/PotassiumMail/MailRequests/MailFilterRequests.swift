import Foundation
import PotassiumChannelCore

extension MailRequests {
    /// Creates a request to read the mailbox's filter configuration.
    public static func listMailboxFilters(
        mailHostingId: Int,
        mailboxName: String
    ) -> APIRequest<InfomaniakResponse<MailFilterConfiguration>> {
        APIRequest(method: .get, path: mailboxFilterPath(mailHostingId, mailboxName))
    }

    /// Creates a request to add a standard mailbox rule.
    public static func createMailboxFilter(
        mailHostingId: Int,
        mailboxName: String,
        payload: MailFilterInput
    ) throws -> APIRequest<InfomaniakResponse<Bool>> {
        try filterMutation(.post, path: mailboxFilterPath(mailHostingId, mailboxName), body: payload)
    }

    /// Creates a request to replace the settings of a standard mailbox rule.
    public static func updateMailboxFilter(
        mailHostingId: Int,
        mailboxName: String,
        payload: MailFilterUpdate
    ) throws -> APIRequest<InfomaniakResponse<Bool>> {
        try filterMutation(.patch, path: mailboxFilterPath(mailHostingId, mailboxName), body: payload)
    }

    /// Creates a request to remove a standard mailbox rule.
    public static func deleteMailboxFilter(
        mailHostingId: Int,
        mailboxName: String,
        name: String
    ) -> APIRequest<InfomaniakResponse<Bool>> {
        deleteFilter(path: mailboxFilterPath(mailHostingId, mailboxName), name: name)
    }

    /// Creates a request to enable or disable a standard mailbox rule.
    public static func setMailboxFilterActivation(
        mailHostingId: Int,
        mailboxName: String,
        name: String,
        isEnabled: Bool
    ) throws -> APIRequest<InfomaniakResponse<Bool>> {
        try filterMutation(
            .put,
            path: mailboxFilterPath(mailHostingId, mailboxName) + "/set_activation",
            body: FilterActivation(name: name, isEnabled: isEnabled)
        )
    }

    /// Creates a request to set the order of the mailbox's standard rules by name.
    public static func reorderMailboxFilters(
        mailHostingId: Int,
        mailboxName: String,
        order: [String]
    ) throws -> APIRequest<InfomaniakResponse<Bool>> {
        try filterMutation(
            .put,
            path: mailboxFilterPath(mailHostingId, mailboxName) + "/reorder",
            body: FilterOrder(order: order)
        )
    }

    /// Creates a request to add an advanced Sieve script.
    public static func createMailboxFilterScript(
        mailHostingId: Int,
        mailboxName: String,
        payload: MailFilterScriptCreate
    ) throws -> APIRequest<InfomaniakResponse<Bool>> {
        try filterMutation(.post, path: mailboxFilterPath(mailHostingId, mailboxName) + "/scripts", body: payload)
    }

    /// Creates a request to update an advanced Sieve script.
    public static func updateMailboxFilterScript(
        mailHostingId: Int,
        mailboxName: String,
        payload: MailFilterScriptUpdate
    ) throws -> APIRequest<InfomaniakResponse<Bool>> {
        try filterMutation(.patch, path: mailboxFilterPath(mailHostingId, mailboxName) + "/scripts", body: payload)
    }

    /// Creates a request to remove an advanced Sieve script.
    public static func deleteMailboxFilterScript(
        mailHostingId: Int,
        mailboxName: String,
        name: String
    ) -> APIRequest<InfomaniakResponse<Bool>> {
        deleteFilter(path: mailboxFilterPath(mailHostingId, mailboxName) + "/scripts", name: name)
    }

    /// Creates a request to enable or disable an advanced Sieve script.
    public static func setMailboxFilterScriptActivation(
        mailHostingId: Int,
        mailboxName: String,
        name: String,
        isEnabled: Bool
    ) throws -> APIRequest<InfomaniakResponse<Bool>> {
        try filterMutation(
            .put,
            path: mailboxFilterPath(mailHostingId, mailboxName) + "/scripts/set_activation",
            body: FilterActivation(name: name, isEnabled: isEnabled)
        )
    }

    /// Creates a request to list folder names and special-folder settings for the mailbox.
    public static func listMailboxFilterFolders(
        mailHostingId: Int,
        mailboxName: String
    ) -> APIRequest<InfomaniakResponse<MailFilterFolders>> {
        APIRequest(method: .get, path: mailboxAuthorizationPath(mailHostingId, mailboxName) + "/folders")
    }

    private static func mailboxAuthorizationPath(_ mailHostingId: Int, _ mailboxName: String) -> String {
        let mailbox = mailboxName.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? ""
        return "/1/mail_hostings/\(mailHostingId)/mailboxes/\(mailbox)/auth"
    }

    private static func mailboxFilterPath(_ mailHostingId: Int, _ mailboxName: String) -> String {
        mailboxAuthorizationPath(mailHostingId, mailboxName) + "/filters"
    }

    private static func filterMutation(
        _ method: HTTPMethod,
        path: String,
        body: some Encodable
    ) throws -> APIRequest<InfomaniakResponse<Bool>> {
        APIRequest(method: method, path: path, body: try JSONEncoder().encode(body))
    }

    private static func deleteFilter(path: String, name: String) -> APIRequest<InfomaniakResponse<Bool>> {
        APIRequest(method: .delete, path: path, queryParameters: [QueryParameter(name: "name", value: .string(name))])
    }
}

private struct FilterActivation: Encodable {
    let name: String
    let isEnabled: Bool

    enum CodingKeys: String, CodingKey {
        case name
        case isEnabled = "is_enabled"
    }
}

private struct FilterOrder: Encodable {
    let order: [String]
}
