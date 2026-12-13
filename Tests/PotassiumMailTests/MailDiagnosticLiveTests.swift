import Foundation
import Testing
import PotassiumChannelCore
@testable import PotassiumMail

private let mailLiveEnvironment = ProcessInfo.processInfo.environment

/// These reads require an explicitly selected mailbox; no access is requested or changed.
@Suite("Mail diagnostic live reads", .enabled(if: mailLiveEnvironment["POTASSIUM_MAIL_LIVE"] == "1", "Set POTASSIUM_MAIL_LIVE=1 and supply a mailbox fixture"))
struct MailDiagnosticLiveTests {
    private func fixture() throws -> (MailService, Int, String) {
        let token = try #require(mailLiveEnvironment["INFOMANIAK_TOKEN"])
        let hosting = try #require(mailLiveEnvironment["POTASSIUM_MAIL_HOSTING_ID"].flatMap(Int.init))
        let mailbox = try #require(mailLiveEnvironment["POTASSIUM_MAILBOX"])
        return (MailService(bearerToken: token), hosting, mailbox)
    }

    @Test func snippetsAndAccess() async throws {
        let (service, hosting, mailbox) = try fixture()
        let snippets = try await service.listEmailSnippets(mailHostingId: hosting, mailboxName: mailbox, page: 1, perPage: 1)
        #expect(snippets.result == "success")
        #expect(snippets.data.count <= 1)
        let access = try await service.mailboxLogsHaveAccess(mailHostingId: hosting, mailboxName: mailbox)
        #expect(access.result == "success")
    }

    @Test(.enabled(if: mailLiveEnvironment["POTASSIUM_MAIL_PERMISSION_GROUPS_JSON"] != nil, "Supply POTASSIUM_MAIL_PERMISSION_GROUPS_JSON with valid mailbox groups"))
    func permission() async throws {
        let (service, _, _) = try fixture()
        let groupsJSON = try #require(mailLiveEnvironment["POTASSIUM_MAIL_PERMISSION_GROUPS_JSON"])
        let groups = try JSONDecoder().decode([[String]].self, from: Data(groupsJSON.utf8))
        #expect(!groups.isEmpty && groups.allSatisfy { !$0.isEmpty && $0.allSatisfy { !$0.isEmpty } })
        let response = try await service.checkMailboxPermission(mailboxes: groups, permission: "can_access_logs")
        #expect(response.result == "success")
    }

    @Test(.enabled(if: mailLiveEnvironment["POTASSIUM_MAIL_LOGS_LIVE"] == "1", "Set POTASSIUM_MAIL_LOGS_LIVE=1 and supply a bounded log fixture"))
    func logs() async throws {
        let (service, hosting, mailbox) = try fixture()
        let access = try await service.mailboxLogsHaveAccess(mailHostingId: hosting, mailboxName: mailbox)
        #expect(access.result == "success")
        #expect(access.data)
        guard access.data else { return }
        let way = try #require(mailLiveEnvironment["POTASSIUM_MAIL_LOG_WAY"])
        #expect(["sent", "received"].contains(way))
        let start = try #require(mailLiveEnvironment["POTASSIUM_MAIL_LOG_START"].flatMap(Int.init))
        let end = try #require(mailLiveEnvironment["POTASSIUM_MAIL_LOG_END"].flatMap(Int.init))
        let response = try await service.listMailboxLogs(mailHostingId: hosting, mailboxName: mailbox, way: way, startAt: start, endAt: end, options: .init(perPage: 1))
        #expect(response.result == "success")
        #expect(response.data.count <= 1)
    }

    @Test(.enabled(if: mailLiveEnvironment["POTASSIUM_MAIL_LOGS_LIVE"] == "1" && !(mailLiveEnvironment["POTASSIUM_MAIL_LOG_MESSAGE_ID"] ?? "").isEmpty, "Enable log reads and supply POTASSIUM_MAIL_LOG_MESSAGE_ID for a valid status fixture"))
    func status() async throws {
        let (service, hosting, mailbox) = try fixture()
        let access = try await service.mailboxLogsHaveAccess(mailHostingId: hosting, mailboxName: mailbox)
        #expect(access.result == "success")
        #expect(access.data)
        guard access.data else { return }
        let way = try #require(mailLiveEnvironment["POTASSIUM_MAIL_LOG_WAY"])
        #expect(["sent", "received"].contains(way))
        let message = try #require(mailLiveEnvironment["POTASSIUM_MAIL_LOG_MESSAGE_ID"])
        let response = try await service.getMailboxLogStatus(mailHostingId: hosting, mailboxName: mailbox, way: way, messageId: message)
        #expect(response.result == "success")
        guard case let .object(payload) = response.data else {
            Issue.record("Expected a log status object")
            return
        }
        #expect(payload["succeed"] != nil)
        #expect(payload["status"] != nil)
    }
}
