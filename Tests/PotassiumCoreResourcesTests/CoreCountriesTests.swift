import Foundation
import Testing
import PotassiumChannelCore
@testable import PotassiumCoreResources

@Test func countryRequestsAndDecoding() throws {
    var options = CoreCountriesOptions()
    options.page = 1
    options.perPage = 5
    options.search = "AL"
    options.onlyEnabled = true
    let request = CoreResourcesRequests.countries(options: options)
    #expect(request.method == .get)
    #expect(request.path == "/1/countries")
    #expect(request.queryParameters.contains(.init(name: "only_enabled", value: .bool(true))))
    #expect(request.queryParameters.contains(.init(name: "per_page", value: .integer(5))))
    #expect(CoreResourcesRequests.country(countryID: 1).path == "/1/countries/1")
    #expect(CoreResourcesRequests.countries().queryParameters.isEmpty)
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .convertFromSnakeCase
    let response = try decoder.decode(PaginatedInfomaniakResponse<[CoreCountry]>.self, from: Data(#"{"result":"success","data":[{"id":1,"name":"ALBANIA","short_name":"AL","is_enabled":true}],"page":1,"items_per_page":5}"#.utf8))
    #expect(response.data.first?.shortName == "AL")
    #expect(response.data.first?.isEnabled == true)
    #expect(response.page == 1)
}
