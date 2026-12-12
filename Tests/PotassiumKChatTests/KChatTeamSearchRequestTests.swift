import Foundation
import Testing
import PotassiumChannelCore
@testable import PotassiumKChat

@Test("team searches encode required and optional search fields")
func teamSearchRequests() async throws {
    let client = InfomaniakAPIClient(configuration: .init(baseURL: URL(string: "https://example.com")!, bearerToken: "test"))
    let options = KChatTeamSearchOptions(terms: "needle", isOrSearch: true, timeZoneOffset: 60, includeDeletedChannels: false, page: 1, perPage: 20)
    let posts = try await client.makeURLRequest(for: KChatRequests.searchTeamPosts(teamId: "team/id", options: options))
    let files = try await client.makeURLRequest(for: KChatRequests.searchTeamFiles(teamId: "team/id", options: options))
    for (request, suffix) in [(posts, "/posts/search"), (files, "/files/search")] {
        #expect(request.httpMethod == "POST")
        #expect(request.url?.absoluteString.contains("team%2Fid\(suffix)") == true)
        let bodyData = try #require(request.httpBody)
        let body = try #require(JSONSerialization.jsonObject(with: bodyData) as? [String: Any])
        #expect(body["terms"] as? String == "needle")
        #expect(body["is_or_search"] as? Bool == true)
        #expect(body["time_zone_offset"] as? Int == 60)
        #expect(body["include_deleted_channels"] as? Bool == false)
        #expect(body["page"] as? Int == 1)
        #expect(body["per_page"] as? Int == 20)
    }
    let threads = try await client.makeURLRequest(for: KChatRequests.listTeamTopThreads(teamId: "team", timeRange: "today", page: 1, perPage: 20))
    let items = URLComponents(url: try #require(threads.url), resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(threads.httpMethod == "GET")
    #expect(items.contains(URLQueryItem(name: "time_range", value: "today")))
    #expect(items.contains(URLQueryItem(name: "page", value: "1")))
    #expect(items.contains(URLQueryItem(name: "per_page", value: "20")))

    let defaults = try await client.makeURLRequest(for: KChatRequests.listTeamTopThreads(teamId: "team", timeRange: "today"))
    let defaultURL = try #require(defaults.url)
    let defaultItems = URLComponents(url: defaultURL, resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(defaultItems.contains(URLQueryItem(name: "page", value: "0")))
    #expect(defaultItems.contains(URLQueryItem(name: "per_page", value: "25")))
}

@Test("team search decodes maps and live empty arrays")
func teamSearchResponses() throws {
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .convertFromSnakeCase
    let emptyPosts = try decoder.decode(KChatPostSearchResult.self, from: Data(#"{"order":[],"posts":[],"matches":null,"has_limitation":""}"#.utf8))
    #expect(emptyPosts.posts?.isEmpty == true)
    let emptyFiles = try decoder.decode(KChatFileSearchResult.self, from: Data(#"{"order":[],"file_infos":[],"next_file_info_id":"","prev_file_info_id":"","has_limitation":""}"#.utf8))
    #expect(emptyFiles.fileInfos?.isEmpty == true)
    #expect(emptyFiles.nextFileInfoId == "")
    let mapped = try decoder.decode(KChatPostSearchResult.self, from: Data(#"{"order":["id"],"posts":{"id":{"id":"id"}},"matches":{"id":["needle"]}}"#.utf8))
    #expect(mapped.posts?["id"]?.id == "id")
    #expect(mapped.matches?["id"] == ["needle"])
    let threads = try decoder.decode(KChatTopThreads.self, from: Data(#"{"has_next":false,"items":[]}"#.utf8))
    #expect(threads.hasNext == false)
}
