import Foundation
import Testing
import PotassiumChannelCore
@testable import PotassiumMail

@Suite("Mail diagnostic requests") struct MailDiagnosticRequestTests {
    @Test func permissionIsReadOnlyQuery() async throws {
        let client = InfomaniakAPIClient(configuration: .init(bearerToken: "test"))
        let request = try MailRequests.checkMailboxPermission(mailboxes: [["123", "alice"]], permission: "can_access_logs")
        let url = try await client.makeURLRequest(for: request)
        #expect(url.httpMethod == "POST")
        #expect(url.url?.path == "/1/mail_hostings/mailboxes/permissions/check")
        let bodyData = try #require(url.httpBody)
        let body = try #require(JSONSerialization.jsonObject(with: bodyData) as? [String: Any])
        #expect(body["mailboxes"] as? [[String]] == [["123", "alice"]])
        #expect(body["permission"] as? String == "can_access_logs")
    }
    @Test func pathSegmentsCannotEscape() async throws {
        let client = InfomaniakAPIClient(configuration: .init(bearerToken: "test"))
        let request = MailRequests.getMailboxLogStatus(mailHostingId: 1, mailboxName: "a/b%2F", way: "sent", messageId: "x/y?#")
        let url = try await client.makeURLRequest(for: request)
        #expect(url.url?.absoluteString.contains("a%2Fb%252F/logs/sent/x%2Fy%3F%23") == true)
    }
    @Test func snippetsAndLogsRequests() async throws {
        let client = InfomaniakAPIClient(configuration: .init(bearerToken: "test"))
        let snippets = try await client.makeURLRequest(for: MailRequests.listEmailSnippets(mailHostingId: 123, mailboxName: "alice", page: 2, orderBy: ["title"]))
        #expect(snippets.url?.path == "/1/mail_hostings/123/mailboxes/alice/email-snippets")
        #expect(URLComponents(url: try #require(snippets.url), resolvingAgainstBaseURL: false)?.queryItems?.contains(URLQueryItem(name: "page", value: "2")) == true)
        let access = try await client.makeURLRequest(for: MailRequests.mailboxLogsHaveAccess(mailHostingId: 123, mailboxName: "alice"))
        #expect(access.url?.path.hasSuffix("/logs/has_access") == true)
        let logs = try await client.makeURLRequest(for: MailRequests.listMailboxLogs(mailHostingId: 123, mailboxName: "alice", way: "sent", startAt: 100, endAt: 200))
        #expect(logs.url?.path.hasSuffix("/logs/sent") == true)
        #expect(URLComponents(url: try #require(logs.url), resolvingAgainstBaseURL: false)?.queryItems?.contains(URLQueryItem(name: "start_at", value: "100")) == true)
        let status = try await client.makeURLRequest(for: MailRequests.getMailboxLogStatus(mailHostingId: 123, mailboxName: "alice", way: "received", messageId: "abc", email: "a@example.com"))
        #expect(status.url?.path.hasSuffix("/logs/received/abc") == true)
        #expect(URLComponents(url: try #require(status.url), resolvingAgainstBaseURL: false)?.queryItems?.contains(URLQueryItem(name: "email", value: "a@example.com")) == true)
    }
}
