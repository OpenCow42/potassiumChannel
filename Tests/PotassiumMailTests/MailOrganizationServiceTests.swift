import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import PotassiumChannelCore
import PotassiumMail
import Testing

@Suite("Mail organization responses")
struct MailOrganizationServiceTests {
    @Test func folderTreeAndMutations() async throws {
        let service = makeService()
        let tree = try await service.listFolderTree(mailboxUUID: "mailbox-id")
        let folder = try #require(tree.data.first)
        #expect(folder.id == "folder-id")
        #expect(folder.path == "Archive")
        #expect(folder.role == "archive")
        #expect(folder.children.first?.name == "2026")
        #expect(folder.children.first?.path == "Archive/2026")
        #expect(folder.children.first?.role == nil)
        #expect(folder.children.first?.totalCount == 3)
        #expect(folder.children.first?.unreadCount == 1)
        #expect(folder.children.first?.threadCount == 2)
        #expect(folder.isFavorite)
        #expect(!folder.isCollapsed)
        #expect(!folder.isFake)
        #expect(folder.separator == "/")

        let created = try await service.createFolder(mailboxUUID: "mailbox-id", name: "Archive")
        #expect(created.data == folder)
        let renamed = try await service.renameFolder(mailboxUUID: "mailbox-id", folderId: "folder-id", name: "Archive")
        #expect(renamed.data == folder)
        let moved = try await service.moveFolder(mailboxUUID: "mailbox-id", folderId: "folder-id", destinationFolderId: "other")
        #expect(moved.data == folder)
        #expect(try await service.deleteFolder(mailboxUUID: "mailbox-id", folderId: "folder-id").data)
    }

    @Test func filterConfigurationAndTargetFolders() async throws {
        let service = makeService()
        let folders = try await service.listMailboxFilterFolders(mailHostingId: 42, mailboxName: "alice").data
        #expect(folders.folders.map(\.name) == ["INBOX", "Archive/2026"])
        #expect(folders.archivesFolder == "Archive")
        let settings = try await service.listMailboxFilters(mailHostingId: 42, mailboxName: "alice").data
        #expect(!settings.useScripts)
        #expect(settings.preventScript)
        #expect(settings.script == "stop;")
        #expect(settings.filters.map(\.name) == ["First", "Second"])
        let first = try #require(settings.filters.first)
        #expect(first.isEnabled)
        #expect(first.hasAllOf)
        #expect(first.conditions.first?.comparisonOperator == "contains")
        #expect(first.templateId == nil)
        #expect(first.actions.map(\.value) == [.string("Archive/2026"), .array([.string("backup@example.test")]), .some(.null)])
        #expect(settings.templates.first?.id == 7)
        #expect(settings.scripts.map(\.isEnabled) == [false, true, true, false, false])
        #expect(settings.scripts.first?.content == "stop;")
    }

    @Test func individualRuleAndScriptMutations() async throws {
        let service = makeService()
        let rule = MailFilterPayload(name: "First", isEnabled: false, hasAllOf: true)
        let script = MailSieveScriptPayload(name: "First", content: "stop;")
        #expect(try await service.createMailboxFilter(mailHostingId: 42, mailboxName: "alice", payload: rule).data)
        #expect(try await service.updateMailboxFilter(mailHostingId: 42, mailboxName: "alice", oldName: "Old", payload: rule).data)
        #expect(try await service.deleteMailboxFilter(mailHostingId: 42, mailboxName: "alice", name: "First").data)
        #expect(try await service.setMailboxFilterActivation(mailHostingId: 42, mailboxName: "alice", name: "First", isEnabled: false).data)
        #expect(try await service.reorderMailboxFilters(mailHostingId: 42, mailboxName: "alice", order: ["Second", "First"]).data)
        #expect(try await service.createMailboxSieveScript(mailHostingId: 42, mailboxName: "alice", payload: script).data)
        #expect(try await service.updateMailboxSieveScript(mailHostingId: 42, mailboxName: "alice", oldName: "Old", payload: script).data)
        #expect(try await service.deleteMailboxSieveScript(mailHostingId: 42, mailboxName: "alice", name: "First").data)
        #expect(try await service.setMailboxSieveScriptActivation(mailHostingId: 42, mailboxName: "alice", name: "First", isEnabled: true).data)
    }

    @Test(arguments: [401, 403, 500])
    func preservesAuthorizationAndServerErrors(status: Int) async throws {
        let service = makeService()
        await #expect(throws: APIClientError.unacceptableStatusCode(status, body: #"{"result":"error"}"#)) {
            try await service.listMailboxFilters(mailHostingId: status, mailboxName: "alice")
        }
    }

    @Test func rejectsUnknownScriptActivationState() {
        let data = Data(#"{"name":"Sample","is_enabled":"unknown","content":"stop;"}"#.utf8)
        #expect(throws: DecodingError.self) {
            try InfomaniakJSONResponseDecoder().decode(MailSieveScript.self, from: data)
        }
    }

    private func makeService() -> MailService {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MailOrganizationURLProtocol.self]
        let client = InfomaniakAPIClient(
            configuration: .init(baseURL: URL(string: "https://mail.example.test")!, bearerToken: "test-token"),
            session: URLSession(configuration: configuration)
        )
        return MailService(client: client)
    }
}

private final class MailOrganizationURLProtocol: URLProtocol, @unchecked Sendable {
    private static let folder = #"""
        {"id":"folder-id","path":"Archive","name":"Archive","role":"archive","total_count":0,"is_fake":false,
         "separator":"/","is_collapsed":false,"is_favorite":true,"unread_count":0,"thread_count":0,
         "children":[{"id":"child","path":"Archive/2026","name":"2026","role":null,"total_count":3,"is_fake":false,
                      "separator":"/","is_collapsed":true,"is_favorite":false,"unread_count":1,"thread_count":2,"children":[]}]}
        """#

    private static let filters = #"""
        {"prevent_script":true,"use_scripts":false,"script":"stop;",
         "scripts":[{"name":"Off","content":"stop;","is_enabled":"false"},
                    {"name":"On","content":"","is_enabled":"true"},
                    {"name":"Other","content":"","is_enabled":"1"},
                    {"name":"Legacy","content":"","is_enabled":"0"},
                    {"name":"Bool","content":"","is_enabled":false}],
         "filters":[{"name":"First","is_enabled":true,"has_all_of":true,"template_id":null,
                     "conditions":[{"property":"subject","operator":"contains","value":"Invoice"}],
                     "actions":[{"type":"move","value":"Archive/2026"},
                                {"type":"forward","value":["backup@example.test"]},{"type":"stop","value":null}]},
                    {"name":"Second","is_enabled":false,"has_all_of":false,"conditions":[],"actions":[]}],
         "templates":[{"id":7,"name":"Template","has_all_conditions":true,"conditions":[],"actions":[],"is_visible":false}]}
        """#

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let url = request.url, let client else { return }
        let (status, json) = response(method: request.httpMethod ?? "", path: url.path)
        let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil)!
        client.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client.urlProtocol(self, didLoad: Data(json.utf8))
        client.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}

    private func response(method: String, path: String) -> (Int, String) {
        guard request.value(forHTTPHeaderField: "Authorization") == "Bearer test-token" else {
            return (401, #"{"result":"error"}"#)
        }
        let settings = "/1/mail_hostings/42/mailboxes/alice/auth"
        let folder = "/api/mail/mailbox-id/folder"
        switch (method, path) {
        case ("GET", folder):
            return success("[\(Self.folder)]")
        case ("POST", folder), ("POST", folder + "/folder-id/rename"), ("POST", folder + "/folder-id/move"):
            return success(Self.folder)
        case ("GET", settings + "/folders"):
            return success(#"{"folders":[{"name":"INBOX"},{"name":"Archive/2026"}],"archives_folder":"Archive"}"#)
        case ("GET", settings + "/filters"):
            return success(Self.filters)
        case ("POST", settings + "/filters"):
            return success("true", status: 201)
        case ("DELETE", folder + "/folder-id"),
             ("PUT", settings + "/filters/set_activation"), ("PUT", settings + "/filters/reorder"),
             ("PATCH", settings + "/filters"), ("DELETE", settings + "/filters"),
             ("POST", settings + "/filters/scripts"), ("PATCH", settings + "/filters/scripts"),
             ("DELETE", settings + "/filters/scripts"), ("PUT", settings + "/filters/scripts/set_activation"):
            return success("true")
        default:
            let status = path.split(separator: "/").dropFirst(2).first.flatMap { Int($0) } ?? 404
            return (status, #"{"result":"error"}"#)
        }
    }

    private func success(_ value: String, status: Int = 200) -> (Int, String) {
        (status, #"{"result":"success","data":\#(value)}"#)
    }
}
