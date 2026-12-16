import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import PotassiumChannelCore
import PotassiumMail
import Testing

@Suite("Mailbox filter API")
struct MailFilterRequestTests {
    private let client = InfomaniakAPIClient(configuration: .init(bearerToken: "test-token"))
    private let hostingId = 123
    private let mailbox = "a/b%2F?#"
    private let filterPath = "/1/mail_hostings/123/mailboxes/a%2Fb%252F%3F%23/auth/filters"

    @Test func standardRuleRequests() async throws {
        let condition = MailFilterCondition(property: "subject", operator: "not_contains", value: "Offer")
        let action = MailFilterActionInput(type: "move", value: "Archive", createAFolder: "Offers")
        let input = MailFilterInput(
            name: "Newsletter",
            isEnabled: true,
            hasAllOf: false,
            conditions: [condition],
            actions: [action],
            templateId: 7
        )
        let createFields: [String: MailJSONValue] = [
            "name": .string("Newsletter"),
            "is_enabled": .bool(true),
            "has_all_of": .bool(false),
            "conditions": .array([.object([
                "property": .string("subject"), "operator": .string("not_contains"), "value": .string("Offer"),
            ])]),
            "actions": .array([.object([
                "type": .string("move"), "value": .string("Archive"), "create_a_folder": .string("Offers"),
            ])]),
            "template_id": .number(7),
        ]

        try await check(
            MailRequests.listMailboxFilters(mailHostingId: hostingId, mailboxName: mailbox),
            method: "GET"
        )
        try await check(
            MailRequests.createMailboxFilter(mailHostingId: hostingId, mailboxName: mailbox, payload: input),
            method: "POST",
            body: createFields
        )

        var updateFields = createFields
        updateFields["old_name"] = .string("Previous")
        try await check(
            MailRequests.updateMailboxFilter(
                mailHostingId: hostingId, mailboxName: mailbox, payload: .init(oldName: "Previous", filter: input)
            ),
            method: "PATCH",
            body: updateFields
        )
        try await check(
            MailRequests.deleteMailboxFilter(mailHostingId: hostingId, mailboxName: mailbox, name: "A+B C &é"),
            method: "DELETE",
            queryName: "A+B C &é"
        )
        try await check(
            MailRequests.setMailboxFilterActivation(
                mailHostingId: hostingId, mailboxName: mailbox, name: "Newsletter", isEnabled: false
            ),
            method: "PUT",
            suffix: "/set_activation",
            body: ["name": .string("Newsletter"), "is_enabled": .bool(false)]
        )
        try await check(
            MailRequests.reorderMailboxFilters(
                mailHostingId: hostingId, mailboxName: mailbox, order: ["Second", "First"]
            ),
            method: "PUT",
            suffix: "/reorder",
            body: ["order": .array([.string("Second"), .string("First")])]
        )
    }

    @Test func optionalRuleFieldsCanBeOmittedOrCleared() async throws {
        let minimal = MailFilterInput(name: "New", isEnabled: true, hasAllOf: true)
        let cleared = MailFilterInput(
            name: "New",
            isEnabled: true,
            hasAllOf: true,
            conditions: [],
            actions: [.init(type: "stop", includeNullValue: true, includeNullCreateAFolder: true)],
            includeNullTemplateId: true
        )
        let minimalFields: [String: MailJSONValue] = [
            "name": .string("New"), "is_enabled": .bool(true), "has_all_of": .bool(true),
        ]

        try await check(
            MailRequests.createMailboxFilter(mailHostingId: hostingId, mailboxName: mailbox, payload: minimal),
            method: "POST",
            body: minimalFields
        )

        var clearedFields = minimalFields
        clearedFields["old_name"] = .string("Old")
        clearedFields["conditions"] = .array([])
        clearedFields["actions"] = .array([.object(["type": .string("stop"), "value": .null, "create_a_folder": .null])])
        clearedFields["template_id"] = .null
        try await check(
            MailRequests.updateMailboxFilter(
                mailHostingId: hostingId, mailboxName: mailbox, payload: .init(oldName: "Old", filter: cleared)
            ),
            method: "PATCH",
            body: clearedFields
        )
    }

    @Test func scriptRequests() async throws {
        let content = "require [\"fileinto\"];\nfileinto \"Archive\";\n"

        try await check(
            MailRequests.createMailboxFilterScript(
                mailHostingId: hostingId, mailboxName: mailbox, payload: .init(name: "Sieve", content: content)
            ),
            method: "POST",
            suffix: "/scripts",
            body: ["name": .string("Sieve"), "content": .string(content)]
        )
        try await check(
            MailRequests.createMailboxFilterScript(
                mailHostingId: hostingId,
                mailboxName: mailbox,
                payload: .init(name: "Sieve", content: content, isEnabled: false)
            ),
            method: "POST",
            suffix: "/scripts",
            body: ["name": .string("Sieve"), "content": .string(content), "is_enabled": .bool(false)]
        )
        try await check(
            MailRequests.updateMailboxFilterScript(
                mailHostingId: hostingId,
                mailboxName: mailbox,
                payload: .init(oldName: "Old", name: "New", content: content, isEnabled: true)
            ),
            method: "PATCH",
            suffix: "/scripts",
            body: [
                "old_name": .string("Old"), "name": .string("New"), "content": .string(content), "is_enabled": .bool(true),
            ]
        )
        try await check(
            MailRequests.deleteMailboxFilterScript(mailHostingId: hostingId, mailboxName: mailbox, name: "A+B C &é"),
            method: "DELETE",
            suffix: "/scripts",
            queryName: "A+B C &é"
        )
        try await check(
            MailRequests.setMailboxFilterScriptActivation(
                mailHostingId: hostingId, mailboxName: mailbox, name: "Sieve", isEnabled: true
            ),
            method: "PUT",
            suffix: "/scripts/set_activation",
            body: ["name": .string("Sieve"), "is_enabled": .bool(true)]
        )
    }

    @Test func folderRequestUsesHostingAPI() async throws {
        let request = try await client.makeURLRequest(for: MailRequests.listMailboxFilterFolders(
            mailHostingId: hostingId, mailboxName: mailbox
        ))
        let url = try #require(request.url)
        #expect(request.httpMethod == "GET")
        #expect(url.host == "api.infomaniak.com")
        let components = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false))
        #expect(components.percentEncodedPath == "/1/mail_hostings/123/mailboxes/a%2Fb%252F%3F%23/auth/folders")
        #expect(components.queryItems ?? [] == [])
        #expect(request.httpBody == nil)
    }

    private func check<Payload>(
        _ request: APIRequest<Payload>,
        method: String,
        suffix: String = "",
        body: [String: MailJSONValue]? = nil,
        queryName: String? = nil
    ) async throws {
        let request = try await client.makeURLRequest(for: request)
        let url = try #require(request.url)
        let components = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false))
        #expect(request.httpMethod == method)
        #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer test-token")
        #expect(components.host == "api.infomaniak.com")
        #expect(components.percentEncodedPath == filterPath + suffix)
        if let body {
            let decoded = try JSONDecoder().decode([String: MailJSONValue].self, from: #require(request.httpBody))
            #expect(decoded == body)
            #expect(request.value(forHTTPHeaderField: "Content-Type") == "application/json")
        } else {
            #expect(request.httpBody == nil)
        }
        if let queryName {
            #expect(components.queryItems == [URLQueryItem(name: "name", value: queryName)])
            #expect(components.percentEncodedQuery?.hasPrefix("name=A%2BB%20C%20%26") == true)
        } else {
            #expect(components.queryItems ?? [] == [])
        }
    }
}

@Suite("Mailbox filter responses")
struct MailFilterResponseTests {
    @Test func serviceReadsTheCompleteConfigurationAndPreservesWireValues() async throws {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MailboxFilterURLProtocol.self]
        let session = URLSession(configuration: configuration)
        defer { session.invalidateAndCancel() }
        let service = MailService(client: InfomaniakAPIClient(
            configuration: .init(baseURL: try #require(URL(string: "https://mail-api.example.test"))),
            session: session
        ))

        let response = try await service.listMailboxFilters(mailHostingId: 123, mailboxName: "example")
        let config = response.data
        #expect(response.result == "success")
        #expect(config.preventScript == false)
        #expect(config.useScripts == true)
        #expect(config.script == "# generated\n")
        #expect(config.additionalFields == ["future_setting": .array([.number(5)])])

        let filter = try #require(config.filters?.first)
        #expect(filter.name == "A rule")
        #expect(filter.isEnabled == false)
        #expect(filter.hasAllOf == true)
        #expect(filter.templateId == nil)
        #expect(filter.additionalFields == ["priority_hint": .number(3)])

        let condition = try #require(filter.conditions?.first)
        #expect(condition.property == "reply-to")
        #expect(condition.operator == "not contains")
        #expect(condition.value == "Example")
        #expect(condition.additionalFields == ["future_key": .bool(true)])

        let actions = try #require(filter.actions)
        #expect(actions.map(\.type) == ["move", "flag_seen", "stop", "future"])
        #expect(actions.map(\.value) == [.string("Archive"), .array([.string("\\Seen")]), .null, nil])
        #expect(actions.first?.createAFolder == "Archive")
        #expect(actions.last?.additionalFields == ["option_name": .string("option")])

        let scripts = try #require(config.scripts)
        #expect(scripts.map(\.isEnabled) == [false, true, nil])
        #expect(scripts.first?.content == "stop;\n")
        #expect(scripts.last?.additionalFields == ["is_enabled": .string("unknown")])

        let template = try #require(config.templates?.first)
        #expect(template.id == 1)
        #expect(template.name == "A template")
        #expect(template.hasAllConditions == false)
        #expect(template.isVisible == true)
        #expect(template.conditions == [])
        #expect(template.actions == [])

        let decodedJSON = try JSONDecoder().decode(MailJSONValue.self, from: MailboxFilterURLProtocol.filterList)
        let encodedJSON = try JSONDecoder().decode(MailJSONValue.self, from: JSONEncoder().encode(response))
        #expect(encodedJSON == decodedJSON)

        let mutation = try await service.updateMailboxFilterScript(
            mailHostingId: 123,
            mailboxName: "example",
            payload: .init(oldName: "A", name: "B", content: "stop;\n", isEnabled: false)
        )
        #expect(mutation.result == "success")
        #expect(mutation.data == false)
    }

    @Test func folderResponsePreservesSpecialFoldersAndUnknownFields() async throws {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MailboxFilterURLProtocol.self]
        let session = URLSession(configuration: configuration)
        defer { session.invalidateAndCancel() }
        let service = MailService(client: InfomaniakAPIClient(
            configuration: .init(baseURL: try #require(URL(string: "https://mail-api.example.test"))),
            session: session
        ))

        let response = try await service.listMailboxFilterFolders(mailHostingId: 123, mailboxName: "example")
        let folders = response.data
        #expect(folders.folders?.map(\.name) == ["INBOX", "Archive/2026"])
        #expect(folders.folders?.last?.additionalFields == ["folder_type": .string("archive")])
        #expect(folders.draftFolder == "Drafts")
        #expect(folders.sentFolder == "Sent")
        #expect(folders.spamFolder == "Spam")
        #expect(folders.trashFolder == "Trash")
        #expect(folders.archivesFolder == "Archive/2026")
        #expect(folders.commercialsFolder == nil)
        #expect(folders.socialNetworksFolder == "Social networks")
    }

    @Test func omittedAndUnrecognizedSettingsRemainIndeterminate() throws {
        let bytes = Data(#"{"prevent_script":"unknown","scripts":[],"filters":[{"name":"Incomplete"}]}"#.utf8)
        let config = try JSONDecoder().decode(MailFilterConfiguration.self, from: bytes)
        #expect(config.preventScript == nil)
        #expect(config.useScripts == nil)
        #expect(config.scripts == [])
        #expect(config.templates == nil)
        #expect(config.additionalFields == ["prevent_script": .string("unknown")])
        let filter = try #require(config.filters?.first)
        #expect(filter.conditions == nil)
        #expect(filter.actions == nil)
        #expect(filter.isEnabled == nil)
        #expect(filter.hasAllOf == nil)
    }

    @Test func malformedEntriesFailDecodingInsteadOfBecomingEmpty() throws {
        let bytes = Data(#"{"filters":[{"is_enabled":true}],"scripts":[]}"#.utf8)
        #expect(throws: DecodingError.self) {
            _ = try JSONDecoder().decode(MailFilterConfiguration.self, from: bytes)
        }
    }
}

private final class MailboxFilterURLProtocol: URLProtocol, @unchecked Sendable {
    static let filterList = Data(#"""
        {
          "result": "success",
          "data": {
            "prevent_script": "false",
            "use_scripts": true,
            "script": "# generated\n",
            "scripts": [
              {"name": "A", "is_enabled": "0", "content": "stop;\n"},
              {"name": "B", "is_enabled": true, "content": "keep;"},
              {"name": "C", "is_enabled": "unknown", "content": "stop;"}
            ],
            "filters": [
              {
                "name": "A rule",
                "is_enabled": false,
                "has_all_of": "1",
                "template_id": null,
                "conditions": [{"property": "reply-to", "operator": "not contains", "value": "Example", "future_key": true}],
                "actions": [
                  {"type": "move", "value": "Archive", "create_a_folder": "Archive"},
                  {"type": "flag_seen", "value": ["\\Seen"], "create_a_folder": null},
                  {"type": "stop", "value": null},
                  {"type": "future", "option_name": "option"}
                ],
                "priority_hint": 3
              }
            ],
            "templates": [{"id": 1, "name": "A template", "has_all_conditions": false, "is_visible": "true", "actions": [], "conditions": []}],
            "future_setting": [5]
          }
        }
        """#.utf8)

    private static let folders = Data(#"""
        {
          "result": "success",
          "data": {
            "folders": [{"name": "INBOX"}, {"name": "Archive/2026", "folder_type": "archive"}],
            "draft_folder": "Drafts",
            "trash_folder": "Trash",
            "sent_folder": "Sent",
            "spam_folder": "Spam",
            "archives_folder": "Archive/2026",
            "commercials_folder": null,
            "social_networks_folder": "Social networks"
          }
        }
        """#.utf8)

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let url = request.url, url.host == "mail-api.example.test" else {
            client?.urlProtocol(self, didFailWithError: URLError(.unsupportedURL))
            return
        }

        let responseBody: Data
        switch (request.httpMethod, url.path) {
        case ("GET", "/1/mail_hostings/123/mailboxes/example/auth/filters"):
            responseBody = Self.filterList
        case ("GET", "/1/mail_hostings/123/mailboxes/example/auth/folders"):
            responseBody = Self.folders
        case ("PATCH", "/1/mail_hostings/123/mailboxes/example/auth/filters/scripts"):
            responseBody = Data(#"{"result":"success","data":false}"#.utf8)
        default:
            client?.urlProtocol(self, didFailWithError: URLError(.unsupportedURL))
            return
        }

        guard let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil) else {
            client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
            return
        }
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: responseBody)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
