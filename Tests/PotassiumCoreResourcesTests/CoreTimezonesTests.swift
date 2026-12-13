import Foundation
import Testing
import PotassiumChannelCore
@testable import PotassiumCoreResources

@Test func timezoneRequestsAndResponses() throws {
    var options = CoreTimezonesOptions()
    options.search = "Zurich"
    options.page = 1
    options.perPage = 5
    let request = CoreResourcesRequests.timezones(options: options)
    #expect(request.method == .get)
    #expect(request.path == "/1/timezones")
    #expect(request.queryParameters.contains(.init(name: "search", value: .string("Zurich"))))
    #expect(request.queryParameters.contains(.init(name: "page", value: .integer(1))))
    #expect(request.queryParameters.contains(.init(name: "per_page", value: .integer(5))))
    #expect(CoreResourcesRequests.timezone(timezoneID: 414).path == "/1/timezones/414")
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .convertFromSnakeCase
    let page = try decoder.decode(PaginatedInfomaniakResponse<[CoreTimezone]>.self, from: Data(#"{"result":"success","data":[{"id":414,"name":"Europe/Zurich","gmt":"01:00"}],"page":1,"pages":1,"items_per_page":5,"total":1}"#.utf8))
    #expect(page.itemsPerPage == 5)
    #expect(page.data.first?.name == "Europe/Zurich")
    let detail = try decoder.decode(InfomaniakResponse<CoreTimezone>.self, from: Data(#"{"result":"success","data":{"id":414,"name":"Europe/Zurich","gmt":"01:00"}}"#.utf8))
    #expect(detail.data == page.data.first)
}
