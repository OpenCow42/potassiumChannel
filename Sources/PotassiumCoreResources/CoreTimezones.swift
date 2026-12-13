import Foundation
import PotassiumChannelCore

/// A timezone returned by Core Resources.
public struct CoreTimezone: Codable, Equatable, Sendable {
    /// Unique timezone identifier.
    public let id: Int
    /// IANA timezone name.
    public let name: String
    /// GMT offset returned by the API.
    public let gmt: String
}

/// Search and pagination options for listing timezones.
public struct CoreTimezonesOptions: Equatable, Sendable {
    /// Text used to filter timezones.
    public var search: String?
    /// One-based page number.
    public var page: Int?
    /// Maximum number of entries per page.
    public var perPage: Int?
    /// Creates options with no filters.
    public init() {}
    var queryParameters: [QueryParameter] {
        var result: [QueryParameter] = []
        if let search { result.append(.init(name: "search", value: .string(search))) }
        if let page { result.append(.init(name: "page", value: .integer(page))) }
        if let perPage { result.append(.init(name: "per_page", value: .integer(perPage))) }
        return result
    }
}

extension CoreResourcesRequests {
    /// Builds a request to list timezones.
    public static func timezones(options: CoreTimezonesOptions = .init()) -> APIRequest<PaginatedInfomaniakResponse<[CoreTimezone]>> {
        APIRequest(method: .get, path: "/1/timezones", queryParameters: options.queryParameters)
    }
    /// Builds a request for one timezone.
    public static func timezone(timezoneID: Int) -> APIRequest<InfomaniakResponse<CoreTimezone>> {
        APIRequest(method: .get, path: "/1/timezones/\(timezoneID)")
    }
}

extension CoreResourcesService {
    /// Lists timezones.
    public func timezones(options: CoreTimezonesOptions = .init()) async throws -> PaginatedInfomaniakResponse<[CoreTimezone]> {
        try await client.send(CoreResourcesRequests.timezones(options: options))
    }
    /// Retrieves one timezone by its identifier.
    public func timezone(timezoneID: Int) async throws -> InfomaniakResponse<CoreTimezone> {
        try await client.send(CoreResourcesRequests.timezone(timezoneID: timezoneID))
    }
}
