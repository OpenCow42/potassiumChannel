import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import PotassiumChannelCore
import Testing
@testable import PotassiumMail

@Suite("Mail folder requests")
struct MailFolderRequestTests {
    /// A Mail-host client that only builds requests.
    private let client = InfomaniakAPIClient(configuration: .init(
        baseURL: APIClientConfiguration.defaultMailBaseURL, bearerToken: "fixture-token"
    ))

    @Test func createsRootAndNestedFolders() async throws {
        let root = try await client.makeURLRequest(for: MailRequests.createFolder(mailboxUUID: "mailbox", name: "Projects"))
        let nested = try await client.makeURLRequest(for: MailRequests.createFolder(
            mailboxUUID: "mailbox", name: "Été", parentPath: "Archive/Projects"
        ))

        #expect(root.httpMethod == "POST")
        #expect(root.url?.host == "mail.infomaniak.com")
        #expect(root.url?.path == "/api/mail/mailbox/folder")
        #expect(root.value(forHTTPHeaderField: "Authorization") == "Bearer fixture-token")
        #expect(root.value(forHTTPHeaderField: "Content-Type") == "application/json")
        #expect(try Self.body(root) == ["name": .string("Projects")])
        #expect(try Self.body(nested) == ["name": .string("Été"), "path": .string("Archive/Projects")])
    }

    @Test func renamesUsingOpaqueFolderIdentifier() async throws {
        let request = try await client.makeURLRequest(for: MailRequests.renameFolder(
            mailboxUUID: "mailbox", folderId: "folder/sequence%2F#?", name: "Next"
        ))
        let url = try #require(request.url)
        let urlComponents = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false))

        #expect(request.httpMethod == "POST")
        #expect(urlComponents.percentEncodedPath == "/api/mail/mailbox/folder/folder%2Fsequence%252F%23%3F/rename")
        #expect(urlComponents.queryItems?.isEmpty != false)
        #expect(try Self.body(request) == ["name": .string("Next")])
    }

    @Test func movesToTheDestinationIdentifier() async throws {
        let request = try await client.makeURLRequest(for: MailRequests.moveFolder(
            mailboxUUID: "mailbox", folderId: "child", parentId: "parent"
        ))
        #expect(request.httpMethod == "POST")
        #expect(request.url?.path == "/api/mail/mailbox/folder/child/move")
        #expect(try Self.body(request) == ["to": .string("parent")])
    }

    @Test func deletesTheSelectedFolder() async throws {
        let request = try await client.makeURLRequest(for: MailRequests.deleteFolder(mailboxUUID: "mailbox", folderId: "folder"))
        #expect(request.httpMethod == "DELETE")
        #expect(request.url?.path == "/api/mail/mailbox/folder/folder")
        #expect(request.httpBody == nil)
        #expect(throws: MailFolderRequestError.invalidIdentifier) {
            try MailRequests.deleteFolder(mailboxUUID: "mailbox", folderId: "..")
        }
        let envelope = try JSONDecoder().decode(MailFolderDeletionResponse.self, from: Data(#"{"result":"success"}"#.utf8))
        #expect(envelope == MailFolderDeletionResponse(result: "success"))
    }

    @Test func readsPropertiesAndNestedChildrenWithoutDiscardingRawFields() throws {
        let rawJSON = #"{"id":"parent","name":"Projects","path":"Projects","separator":"/","role":null,"total_count":2,"unread_count":1,"is_fake":false,"children":[{"id":"child","name":"2026","path":"Projects/2026","total_count":0,"is_fake":true}]}"#
        let folder = try JSONDecoder().decode(MailFolder.self, from: Data(rawJSON.utf8))
        let child = try #require(folder.children.first)
        #expect(folder.id == "parent")
        #expect(folder.name == "Projects")
        #expect(folder.path == "Projects")
        #expect(folder.role == nil)
        #expect(folder.separator == "/")
        #expect(folder.totalCount == 2)
        #expect(folder.unreadCount == 1)
        #expect(!folder.isFake)
        #expect(child.id == "child")
        #expect(child.totalCount == 0)
        #expect(child.unreadCount == nil)
        #expect(child.isFake)
        #expect(folder.values["role"] == .null)
    }

    /// Reads the JSON request body for comparison.
    private static func body(_ request: URLRequest) throws -> [String: MailJSONValue] {
        try JSONDecoder().decode([String: MailJSONValue].self, from: #require(request.httpBody))
    }
}
