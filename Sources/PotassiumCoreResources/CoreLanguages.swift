import Foundation
import PotassiumChannelCore

/// A supported Infomaniak language.
public struct CoreLanguage: Codable, Equatable, Sendable {
    /// The API's language identifier.
    public let id: Int
    /// The language's display name.
    public let name: String
    /// The API's abbreviated name.
    public let shortName: String
    /// The language and region identifier.
    public let locale: String
    /// The language identifier without a region.
    public let shortLocale: String
}

/// Pagination for the supported language list.
public struct CoreLanguagesOptions: Equatable, Sendable {
    /// The requested page number.
    public var page: Int?
    /// The maximum number of languages per page.
    public var perPage: Int?
    /// Creates options that leave pagination to the API.
    public init() {}
    /// Encodes the pagination options that have been set.
    var queryParameters: [QueryParameter] {
        var result: [QueryParameter] = []
        if let page { result.append(.init(name: "page", value: .integer(page))) }
        if let perPage { result.append(.init(name: "per_page", value: .integer(perPage))) }
        return result
    }
}

extension CoreResourcesRequests {
    /// Builds a request for the supported languages.
    public static func languages(options: CoreLanguagesOptions = .init()) -> APIRequest<PaginatedInfomaniakResponse<[CoreLanguage]>> {
        APIRequest(method: .get, path: "/1/languages", queryParameters: options.queryParameters)
    }
    /// Builds a request for one language by ID.
    public static func language(languageID: Int) -> APIRequest<InfomaniakResponse<CoreLanguage>> {
        APIRequest(method: .get, path: "/1/languages/\(languageID)")
    }
}

extension CoreResourcesService {
    /// Lists the supported languages.
    public func languages(options: CoreLanguagesOptions = .init()) async throws -> PaginatedInfomaniakResponse<[CoreLanguage]> {
        try await client.send(CoreResourcesRequests.languages(options: options))
    }
    /// Reads one supported language by ID.
    public func language(languageID: Int) async throws -> InfomaniakResponse<CoreLanguage> {
        try await client.send(CoreResourcesRequests.language(languageID: languageID))
    }
}
