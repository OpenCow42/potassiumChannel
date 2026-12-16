import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import PotassiumChannelCore
import PotassiumMail
import Testing

@Suite("Mail organization requests")
struct MailOrganizationRequestTests {
    private let settingsPath = "/1/mail_hostings/42/mailboxes/alice+mail/auth"

    @Test func folderRequestShapes() throws {
        let path = "/api/mail/mailbox-id/folder"
        let list = try MailRequests.listFolderTree(mailboxUUID: "mailbox-id")
        #expect(list.method == .get)
        #expect(list.path == path)
        #expect(list.queryParameters == [.init(name: "with", value: .string("ik-static"))])
        #expect(try MailRequests.listFolderTree(mailboxUUID: "mailbox-id", includedResources: nil).queryParameters.isEmpty)

        try check(
            MailRequests.createFolder(mailboxUUID: "mailbox-id", name: "Receipts"),
            method: .post, path: path, body: ["name": .string("Receipts")]
        )
        try check(
            MailRequests.createFolder(mailboxUUID: "mailbox-id", name: "2026", parentPath: "Work/Receipts"),
            method: .post, path: path, body: ["name": .string("2026"), "path": .string("Work/Receipts")]
        )
        try check(
            MailRequests.renameFolder(mailboxUUID: "mailbox-id", folderId: "folder-id", name: "Invoices"),
            method: .post, path: path + "/folder-id/rename", body: ["name": .string("Invoices")]
        )
        try check(
            MailRequests.moveFolder(mailboxUUID: "mailbox-id", folderId: "folder-id", destinationFolderId: "parent-id"),
            method: .post, path: path + "/folder-id/move", body: ["to": .string("parent-id")]
        )
        let delete = try MailRequests.deleteFolder(mailboxUUID: "mailbox-id", folderId: "folder-id")
        #expect(delete.method == .delete)
        #expect(delete.path == path + "/folder-id")
        #expect(delete.body == nil)
    }

    @Test func standardFilterRequestShapes() async throws {
        let path = settingsPath + "/filters"
        let folders = try MailRequests.listMailboxFilterFolders(mailHostingId: 42, mailboxName: "alice+mail")
        #expect(folders.method == .get)
        #expect(folders.path == settingsPath + "/folders")

        let list = try MailRequests.listMailboxFilters(mailHostingId: 42, mailboxName: "alice+mail")
        #expect(list.method == .get)
        #expect(list.path == path)
        let payload = MailFilterPayload(
            name: "Receipts",
            isEnabled: true,
            hasAllOf: false,
            conditions: [
                .init(property: "from", comparisonOperator: "is", value: "sales@example.test"),
                .init(property: "subject", comparisonOperator: "not_contains", value: "Canceled"),
            ],
            actions: [
                .init(type: "flag_seen"),
                .init(type: "move", value: "Receipts", createAFolder: "Receipts"),
                .init(type: "stop"),
            ],
            templateId: 7
        )
        let fields: [String: MailJSONValue] = [
            "name": .string("Receipts"),
            "is_enabled": .bool(true),
            "has_all_of": .bool(false),
            "conditions": .array([
                .object(["property": .string("from"), "operator": .string("is"), "value": .string("sales@example.test")]),
                .object(["property": .string("subject"), "operator": .string("not_contains"), "value": .string("Canceled")]),
            ]),
            "actions": .array([
                .object(["type": .string("flag_seen")]),
                .object(["type": .string("move"), "value": .string("Receipts"), "create_a_folder": .string("Receipts")]),
                .object(["type": .string("stop")]),
            ]),
            "template_id": .number(7),
        ]
        try check(
            MailRequests.createMailboxFilter(mailHostingId: 42, mailboxName: "alice+mail", payload: payload),
            method: .post, path: path, body: fields
        )
        var update = fields
        update["old_name"] = .string("Orders")
        try check(
            MailRequests.updateMailboxFilter(mailHostingId: 42, mailboxName: "alice+mail", oldName: "Orders", payload: payload),
            method: .patch, path: path, body: update
        )
        try check(
            MailRequests.setMailboxFilterActivation(mailHostingId: 42, mailboxName: "alice+mail", name: "Receipts", isEnabled: false),
            method: .put, path: path + "/set_activation", body: ["name": .string("Receipts"), "is_enabled": .bool(false)]
        )
        try check(
            MailRequests.reorderMailboxFilters(mailHostingId: 42, mailboxName: "alice+mail", order: ["Existing", "Receipts"]),
            method: .put, path: path + "/reorder", body: ["order": .array([.string("Existing"), .string("Receipts")])]
        )
        try await checkDelete(
            MailRequests.deleteMailboxFilter(mailHostingId: 42, mailboxName: "alice+mail", name: "A & B+/#?"),
            path: path, name: "A & B+/#?"
        )
    }

    @Test func advancedScriptRequestShapes() async throws {
        let path = settingsPath + "/filters/scripts"
        let payload = MailSieveScriptPayload(name: "new", content: "stop;\n")
        let fields: [String: MailJSONValue] = [
            "name": .string("new"), "content": .string("stop;\n"), "is_enabled": .bool(false),
        ]
        try check(
            MailRequests.createMailboxSieveScript(mailHostingId: 42, mailboxName: "alice+mail", payload: payload),
            method: .post, path: path, body: fields
        )
        var update = fields
        update["old_name"] = .string("old")
        try check(
            MailRequests.updateMailboxSieveScript(mailHostingId: 42, mailboxName: "alice+mail", oldName: "old", payload: payload),
            method: .patch, path: path, body: update
        )
        try check(
            MailRequests.setMailboxSieveScriptActivation(mailHostingId: 42, mailboxName: "alice+mail", name: "new", isEnabled: true),
            method: .put, path: path + "/set_activation", body: ["name": .string("new"), "is_enabled": .bool(true)]
        )
        try await checkDelete(
            MailRequests.deleteMailboxSieveScript(mailHostingId: 42, mailboxName: "alice+mail", name: "new + old"),
            path: path, name: "new + old"
        )
    }

    @Test(arguments: ["", ".", "..", "  ", "../x", "a/b", "a\\b", "a%2fb", "a?b", "a#b", "a;b", "a\nb"])
    func rejectsUnsafePathComponents(value: String) {
        #expect(throws: MailOrganizationRequestError.invalidPathComponent("mailboxUUID")) {
            try MailRequests.listFolderTree(mailboxUUID: value)
        }
        #expect(throws: MailOrganizationRequestError.invalidPathComponent("folderId")) {
            try MailRequests.deleteFolder(mailboxUUID: "mailbox-id", folderId: value)
        }
        #expect(throws: MailOrganizationRequestError.invalidPathComponent("mailboxName")) {
            try MailRequests.listMailboxFilters(mailHostingId: 42, mailboxName: value)
        }
    }

    @Test func rejectsInvalidHostingIdentifier() {
        #expect(throws: MailOrganizationRequestError.invalidMailHostingId) {
            try MailRequests.listMailboxFilterFolders(mailHostingId: 0, mailboxName: "alice")
        }
    }

    private func check<Response>(
        _ request: APIRequest<Response>,
        method: HTTPMethod,
        path: String,
        body: [String: MailJSONValue]
    ) throws {
        #expect(request.method == method)
        #expect(request.path == path)
        #expect(request.queryParameters.isEmpty)
        let data = try #require(request.body)
        #expect(try JSONDecoder().decode([String: MailJSONValue].self, from: data) == body)
    }

    private func checkDelete(
        _ request: APIRequest<InfomaniakResponse<Bool>>,
        path: String,
        name: String
    ) async throws {
        let client = InfomaniakAPIClient(configuration: .init(bearerToken: "test-token"))
        let urlRequest = try await client.makeURLRequest(for: request)
        let url = try #require(urlRequest.url)
        let components = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false))
        #expect(urlRequest.httpMethod == "DELETE")
        #expect(components.path == path)
        #expect(components.queryItems == [URLQueryItem(name: "name", value: name)])
        #expect(components.percentEncodedQuery?.contains("%2B") == true)
        #expect(components.percentEncodedQuery?.contains("+") == false)
        #expect(urlRequest.httpBody == nil)
    }
}
