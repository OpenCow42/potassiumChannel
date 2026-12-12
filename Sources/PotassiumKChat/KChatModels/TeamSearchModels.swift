import Foundation

/// Options shared by team post and file search.
public struct KChatTeamSearchOptions: Encodable, Equatable, Sendable {
    public let terms: String
    public let isOrSearch: Bool
    public let timeZoneOffset: Int?
    public let includeDeletedChannels: Bool?
    public let page: Int?
    public let perPage: Int?
    public init(
        terms: String,
        isOrSearch: Bool = false,
        timeZoneOffset: Int? = nil,
        includeDeletedChannels: Bool? = nil,
        page: Int? = nil,
        perPage: Int? = nil
    ) {
        self.terms = terms
        self.isOrSearch = isOrSearch
        self.timeZoneOffset = timeZoneOffset
        self.includeDeletedChannels = includeDeletedChannels
        self.page = page
        self.perPage = perPage
    }

    enum CodingKeys: String, CodingKey {
        case terms, page
        case isOrSearch = "is_or_search"
        case timeZoneOffset = "time_zone_offset"
        case includeDeletedChannels = "include_deleted_channels"
        case perPage = "per_page"
    }
}

/// A team post search page, including matched terms and result order.
public struct KChatPostSearchResult: Codable, Equatable, Sendable {
    public let order: [String]?
    public let posts: [String: KChatPost]?
    public let matches: [String: [String]]?
    public let hasLimitation: String?
    enum CodingKeys: String, CodingKey {
        case order, posts, matches, hasLimitation
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        order = try container.decodeIfPresent([String].self, forKey: .order)
        if let array = try? container.decode([KChatPost].self, forKey: .posts), array.isEmpty {
            posts = [:]
        } else {
            posts = try container.decodeIfPresent([String: KChatPost].self, forKey: .posts)
        }
        matches = try container.decodeIfPresent([String: [String]].self, forKey: .matches)
        hasLimitation = try container.decodeIfPresent(String.self, forKey: .hasLimitation)
    }
}

/// A team file search page, including result order and continuation IDs.
public struct KChatFileSearchResult: Codable, Equatable, Sendable {
    public let order: [String]?
    public let fileInfos: [String: KChatFileInfo]?
    public let nextFileInfoId: String?
    public let prevFileInfoId: String?
    public let hasLimitation: String?
    enum CodingKeys: String, CodingKey {
        case order, fileInfos, nextFileInfoId, prevFileInfoId, hasLimitation
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        order = try container.decodeIfPresent([String].self, forKey: .order)
        if let array = try? container.decode([KChatFileInfo].self, forKey: .fileInfos), array.isEmpty {
            fileInfos = [:]
        } else {
            fileInfos = try container.decodeIfPresent([String: KChatFileInfo].self, forKey: .fileInfos)
        }
        nextFileInfoId = try container.decodeIfPresent(String.self, forKey: .nextFileInfoId)
        prevFileInfoId = try container.decodeIfPresent(String.self, forKey: .prevFileInfoId)
        hasLimitation = try container.decodeIfPresent(String.self, forKey: .hasLimitation)
    }
}

/// A page of top threads visible within a team.
public struct KChatTopThreads: Codable, Equatable, Sendable {
    public let hasNext: Bool?
    public let items: [KChatTopThread]?
}
/// A top thread and its channel and participant information.
public struct KChatTopThread: Codable, Equatable, Sendable {
    public let post: KChatPost?
    public let channelId: String?
    public let channelDisplayName: String?
    public let channelName: String?
    public let participants: [String]?
    public let userInformation: KChatInsightUserInformation?
    enum CodingKeys: String, CodingKey {
        case post, channelId, channelDisplayName, channelName, userInformation
        case participants = "Participants"
    }
}
/// User information attached to a thread insight.
public struct KChatInsightUserInformation: Codable, Equatable, Sendable {
    public let id: String?
    public let firstName: String?
    public let lastName: String?
    public let nickname: String?
    public let username: String?
    public let lastPictureUpdate: String?
    public let createAt: Int64?
}
