import Foundation
import PotassiumChannelCore

extension KChatRequests {
    /// Searches posts visible within a team.
    public static func searchTeamPosts(teamId: String, options: KChatTeamSearchOptions) throws -> APIRequest<KChatPostSearchResult> {
        APIRequest(method: .post, path: "/api/v4/teams/\(percentEncodePathSegment(teamId))/posts/search", body: try JSONEncoder().encode(options))
    }
    /// Searches files visible within a team.
    public static func searchTeamFiles(teamId: String, options: KChatTeamSearchOptions) throws -> APIRequest<KChatFileSearchResult> {
        APIRequest(method: .post, path: "/api/v4/teams/\(percentEncodePathSegment(teamId))/files/search", body: try JSONEncoder().encode(options))
    }
    /// Lists top threads in a team for a specified time range.
    public static func listTeamTopThreads(teamId: String, timeRange: String, page: Int? = nil, perPage: Int? = nil) -> APIRequest<KChatTopThreads> {
        let query = [
            QueryParameter(name: "time_range", value: .string(timeRange)),
            QueryParameter(name: "page", value: .integer(page ?? 0)),
            QueryParameter(name: "per_page", value: .integer(perPage ?? 25)),
        ]
        return APIRequest(method: .get, path: "/api/v4/teams/\(percentEncodePathSegment(teamId))/top/threads", queryParameters: query)
    }
}
