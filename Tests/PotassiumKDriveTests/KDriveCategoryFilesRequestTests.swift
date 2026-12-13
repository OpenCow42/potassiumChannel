import Foundation
import Testing
import PotassiumChannelCore
@testable import PotassiumKDrive

@Test("category files request includes cursor and sorting")
func categoryFilesRequest() async throws {
    let client = InfomaniakAPIClient(configuration: APIClientConfiguration(baseURL: URL(string: "https://api.infomaniak.com")!, bearerToken: "test"))
    let request = KDriveRequests.listCategoryFiles(driveId: 100, categoryId: 42, with: "categories", options: .init(cursor: "next", limit: 5, orderBy: ["name", "type"], order: "desc", orderFor: ["name": "asc"]))
    let url = try #require(try await client.makeURLRequest(for: request).url)
    let query = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(url.path == "/3/drive/100/categories/42/files")
    for item in [URLQueryItem(name: "with", value: "categories"), URLQueryItem(name: "cursor", value: "next"), URLQueryItem(name: "limit", value: "5"), URLQueryItem(name: "order_by", value: "name"), URLQueryItem(name: "order_by", value: "type"), URLQueryItem(name: "order", value: "desc"), URLQueryItem(name: "order_for[name]", value: "asc")] { #expect(query.contains(item)) }
}
