import Foundation
import PotassiumChannelCore

/// Filtering and pagination for mailbox delivery logs.
public struct MailLogOptions: Sendable {
    public var date: String?
    public var domain: String?
    public var page: Int?
    public var perPage: Int?

    public init(date: String? = nil, domain: String? = nil, page: Int? = nil, perPage: Int? = nil) {
        self.date = date
        self.domain = domain
        self.page = page
        self.perPage = perPage
    }
}

private func diagnosticPathSegment(_ value: String) -> String {
    value.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? ""
}

extension MailRequests {
    /// Checks a permission across mailbox groups. This POST only queries access.
    public static func checkMailboxPermission(mailboxes: [[String]], permission: String) throws -> APIRequest<InfomaniakResponse<Bool>> {
        struct Body: Encodable {
            let mailboxes: [[String]]
            let permission: String
        }
        return APIRequest(method: .post, path: "/1/mail_hostings/mailboxes/permissions/check", body: try JSONEncoder().encode(Body(mailboxes: mailboxes, permission: permission)))
    }
    public static func listEmailSnippets(mailHostingId: Int, mailboxName: String, includedResources: String? = nil, page: Int? = nil, perPage: Int? = nil, order: String? = nil, orderBy: [String] = [], orderFor: [String: String] = [:]) -> APIRequest<PaginatedInfomaniakResponse<[MailJSONValue]>> {
        var queryParameters: [QueryParameter] = []
        if let includedResources { queryParameters.append(.init(name: "with", value: .string(includedResources))) }
        if let page { queryParameters.append(.init(name: "page", value: .integer(page))) }
        if let perPage { queryParameters.append(.init(name: "per_page", value: .integer(perPage))) }
        if let order { queryParameters.append(.init(name: "order", value: .string(order))) }
        for field in orderBy { queryParameters.append(.init(name: "order_by[]", value: .string(field))) }
        for (field, direction) in orderFor.sorted(by: { $0.key < $1.key }) { queryParameters.append(.init(name: "order_for[\(field)]", value: .string(direction))) }
        return APIRequest(method: .get, path: "/1/mail_hostings/\(mailHostingId)/mailboxes/\(diagnosticPathSegment(mailboxName))/email-snippets", queryParameters: queryParameters)
    }
    public static func mailboxLogsHaveAccess(mailHostingId: Int, mailboxName: String) -> APIRequest<InfomaniakResponse<Bool>> {
        APIRequest(method: .get, path: "/1/mail_hostings/\(mailHostingId)/mailboxes/\(diagnosticPathSegment(mailboxName))/logs/has_access")
    }
    public static func listMailboxLogs(mailHostingId: Int, mailboxName: String, way: String, startAt: Int, endAt: Int, options: MailLogOptions = .init()) -> APIRequest<InfomaniakResponse<[MailJSONValue]>> {
        var queryParameters: [QueryParameter] = [.init(name: "start_at", value: .integer(startAt)), .init(name: "end_at", value: .integer(endAt))]
        if let date = options.date { queryParameters.append(.init(name: "date", value: .string(date))) }
        if let domain = options.domain { queryParameters.append(.init(name: "domain", value: .string(domain))) }
        if let page = options.page { queryParameters.append(.init(name: "page", value: .integer(page))) }
        if let perPage = options.perPage { queryParameters.append(.init(name: "per_page", value: .integer(perPage))) }
        return APIRequest(method: .get, path: "/1/mail_hostings/\(mailHostingId)/mailboxes/\(diagnosticPathSegment(mailboxName))/logs/\(diagnosticPathSegment(way))", queryParameters: queryParameters)
    }
    public static func getMailboxLogStatus(mailHostingId: Int, mailboxName: String, way: String, messageId: String, date: Int? = nil, email: String? = nil, page: Int? = nil, perPage: Int? = nil) -> APIRequest<InfomaniakResponse<MailJSONValue>> {
        var queryParameters: [QueryParameter] = []
        if let date { queryParameters.append(.init(name: "date", value: .integer(date))) }
        if let email { queryParameters.append(.init(name: "email", value: .string(email))) }
        if let page { queryParameters.append(.init(name: "page", value: .integer(page))) }
        if let perPage { queryParameters.append(.init(name: "per_page", value: .integer(perPage))) }
        return APIRequest(method: .get, path: "/1/mail_hostings/\(mailHostingId)/mailboxes/\(diagnosticPathSegment(mailboxName))/logs/\(diagnosticPathSegment(way))/\(diagnosticPathSegment(messageId))", queryParameters: queryParameters)
    }
}
