import Foundation
import PotassiumChannelCore

/// A country available through Core Resources.
public struct CoreCountry: Codable, Equatable, Sendable {
    /// Unique country identifier.
    public let id: Int
    /// Country name.
    public let name: String
    /// Short country code.
    public let shortName: String
    /// Whether the country is enabled.
    public let isEnabled: Bool
}

/// Filters and pagination for the country list.
public struct CoreCountriesOptions: Equatable, Sendable {
    /// Requested page number.
    public var page: Int?
    /// Number of countries per page.
    public var perPage: Int?
    /// Text used to filter countries.
    public var search: String?
    /// Whether to return only enabled countries.
    public var onlyEnabled: Bool?
    /// Creates options with no filters or pagination overrides.
    public init() {}
    var queryParameters: [QueryParameter] {
        var values: [QueryParameter] = []
        if let page { values.append(.init(name: "page", value: .integer(page))) }
        if let perPage { values.append(.init(name: "per_page", value: .integer(perPage))) }
        if let search { values.append(.init(name: "search", value: .string(search))) }
        if let onlyEnabled { values.append(.init(name: "only_enabled", value: .bool(onlyEnabled))) }
        return values
    }
}

extension CoreResourcesRequests {
    /// Builds a request for a paginated list of countries.
    public static func countries(options: CoreCountriesOptions = .init()) -> APIRequest<PaginatedInfomaniakResponse<[CoreCountry]>> {
        APIRequest(method: .get, path: "/1/countries", queryParameters: options.queryParameters)
    }
    /// Builds a request for one country by its identifier.
    public static func country(countryID: Int) -> APIRequest<InfomaniakResponse<CoreCountry>> {
        APIRequest(method: .get, path: "/1/countries/\(countryID)")
    }
}

extension CoreResourcesService {
    /// Retrieves a paginated list of countries.
    public func countries(options: CoreCountriesOptions = .init()) async throws -> PaginatedInfomaniakResponse<[CoreCountry]> {
        try await client.send(CoreResourcesRequests.countries(options: options))
    }
    /// Retrieves one country by its identifier.
    public func country(countryID: Int) async throws -> InfomaniakResponse<CoreCountry> {
        try await client.send(CoreResourcesRequests.country(countryID: countryID))
    }
}
