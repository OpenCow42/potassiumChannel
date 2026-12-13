import Foundation
import Testing
import PotassiumChannelCore
@testable import PotassiumTools

@Suite("Public FAQ requests") struct ToolsRequestTests {
    @Test func anonymousAndAuthenticatedHeaders() async throws {
        let anonymous = InfomaniakAPIClient(configuration: .init())
        let url = try await anonymous.makeURLRequest(for: ToolsRequests.popularFAQs(lang: "fr"))
        #expect(url.httpMethod == "GET")
        #expect(url.value(forHTTPHeaderField: "Authorization") == nil)
        #expect(url.url?.path == "/2/faqs/popular")
        let authenticated = InfomaniakAPIClient(configuration: .init(bearerToken: "fixture"))
        let authURL = try await authenticated.makeURLRequest(for: ToolsRequests.faqServices())
        #expect(authURL.value(forHTTPHeaderField: "Authorization") == "Bearer fixture")
    }
    @Test func pathsAndFilters() async throws {
        let client = InfomaniakAPIClient(configuration: .init())
        let request = ToolsRequests.searchFAQs(q: "mail & dns", query: "filter", options: .init(lang: "de", page: 2, perPage: 10))
        let url = try await client.makeURLRequest(for: request)
        #expect(url.url?.path == "/2/faqs")
        let requestURL = try #require(url.url)
        let pairs = try #require(URLComponents(url: requestURL, resolvingAgainstBaseURL: false)?.queryItems)
        #expect(pairs.contains(URLQueryItem(name: "q", value: "mail & dns")))
        #expect(pairs.contains(URLQueryItem(name: "query", value: "filter")))
        #expect(pairs.contains(URLQueryItem(name: "per_page", value: "10")))
        let service = try await client.makeURLRequest(for: ToolsRequests.faqsForService("a/b%2F"))
        #expect(service.url?.absoluteString.contains("/2/faqs/services/a%2Fb%252F") == true)
        let faq = try await client.makeURLRequest(for: ToolsRequests.faq(id: 123, lang: "it"))
        #expect(faq.url?.path == "/2/faqs/123")
        let services = try await client.makeURLRequest(for: ToolsRequests.faqServices())
        #expect(services.url?.path == "/2/faqs/services")
    }
    @Test func decodesSearchAndServicePayloads() throws {
        let decoder = InfomaniakJSONResponseDecoder()
        let list = Data(#"{"result":"success","data":[{"id":42,"title":"Help","service_ids":[3],"content_text":"Text"}],"page":1,"pages":1,"items_per_page":20,"total":1}"#.utf8)
        let response = try decoder.decode(PaginatedInfomaniakResponse<[ToolsFAQ]>.self, from: list)
        #expect(response.data.first?.id == 42)
        #expect(response.data.first?.serviceIds == [3])
        #expect(response.data.first?.contentText == "Text")
        let service = Data(#"{"result":"success","data":{"service":{"id":3,"name":"Mail","slug":"mail"},"faqs":[{"id":42}]},"page":1}"#.utf8)
        let grouped = try decoder.decode(PaginatedInfomaniakResponse<ToolsServiceFAQs>.self, from: service)
        #expect(grouped.data.service.slug == "mail")
        #expect(grouped.data.faqs.first?.id == 42)
    }
}
