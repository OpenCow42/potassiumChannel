import Foundation
import PotassiumChannelCore

/// Published FAQ fields. Optional fields accommodate variations between list and detail responses.
public struct ToolsFAQ: Codable, Sendable, Equatable {
    public let id: Int?
    public let title: String?
    public let slug: String?
    public let content: String?
    public let contentText: String?
    public let hint: String?
    public let updatedAt: String?
    public let serviceIds: [Int]?
    public let isPublished: Bool?
}

public struct ToolsFAQService: Codable, Sendable, Equatable {
    public let id: Int?
    public let name: String?
    public let slug: String?
}

public struct ToolsServiceFAQs: Codable, Sendable, Equatable {
    public let service: ToolsFAQService
    public let faqs: [ToolsFAQ]
}

public struct ToolsFAQOptions: Sendable, Equatable {
    public var lang: String?
    public var page: Int?
    public var perPage: Int?
    public init(lang: String? = nil, page: Int? = nil, perPage: Int? = nil) {
        self.lang = lang
        self.page = page
        self.perPage = perPage
    }

    fileprivate var query: [QueryParameter] {
        var result: [QueryParameter] = []
        if let lang { result.append(.init(name: "lang", value: .string(lang))) }
        if let page { result.append(.init(name: "page", value: .integer(page))) }
        if let perPage { result.append(.init(name: "per_page", value: .integer(perPage))) }
        return result
    }
}

public enum ToolsRequests {
    public static func searchFAQs(
        q: String? = nil, query: String? = nil, options: ToolsFAQOptions = .init()
    ) -> APIRequest<PaginatedInfomaniakResponse<[ToolsFAQ]>> {
        var queryParameters = options.query
        if let q { queryParameters.append(.init(name: "q", value: .string(q))) }
        if let query { queryParameters.append(.init(name: "query", value: .string(query))) }
        return APIRequest(method: .get, path: "/2/faqs", queryParameters: queryParameters)
    }

    public static func popularFAQs(lang: String? = nil) -> APIRequest<InfomaniakResponse<[ToolsFAQ]>> {
        APIRequest(
            method: .get, path: "/2/faqs/popular", queryParameters: ToolsFAQOptions(lang: lang).query)
    }

    public static func faqServices(lang: String? = nil) -> APIRequest<
        InfomaniakResponse<[ToolsFAQService]>
    > {
        APIRequest(
            method: .get, path: "/2/faqs/services", queryParameters: ToolsFAQOptions(lang: lang).query)
    }

    public static func faqsForService(_ slug: String, options: ToolsFAQOptions = .init())
        -> APIRequest<PaginatedInfomaniakResponse<ToolsServiceFAQs>>
    {
        let segment = slug.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? ""
        return APIRequest(
            method: .get, path: "/2/faqs/services/\(segment)", queryParameters: options.query)
    }

    public static func faq(id: Int, lang: String? = nil) -> APIRequest<InfomaniakResponse<ToolsFAQ>> {
        APIRequest(
            method: .get, path: "/2/faqs/\(id)", queryParameters: ToolsFAQOptions(lang: lang).query)
    }
}

public struct ToolsService: Sendable {
    private let client: InfomaniakAPIClient
    public init(client: InfomaniakAPIClient = InfomaniakAPIClient(configuration: .init())) {
        self.client = client
    }

    public func searchFAQs(q: String? = nil, query: String? = nil, options: ToolsFAQOptions = .init())
        async throws -> PaginatedInfomaniakResponse<[ToolsFAQ]>
    {
        try await client.send(ToolsRequests.searchFAQs(q: q, query: query, options: options))
    }

    public func popularFAQs(lang: String? = nil) async throws -> InfomaniakResponse<[ToolsFAQ]> {
        try await client.send(ToolsRequests.popularFAQs(lang: lang))
    }

    public func faqServices(lang: String? = nil) async throws -> InfomaniakResponse<[ToolsFAQService]> {
        try await client.send(ToolsRequests.faqServices(lang: lang))
    }

    public func faqsForService(_ slug: String, options: ToolsFAQOptions = .init()) async throws
        -> PaginatedInfomaniakResponse<ToolsServiceFAQs>
    {
        try await client.send(ToolsRequests.faqsForService(slug, options: options))
    }

    public func faq(id: Int, lang: String? = nil) async throws -> InfomaniakResponse<ToolsFAQ> {
        try await client.send(ToolsRequests.faq(id: id, lang: lang))
    }
}
