import Foundation
import Testing
import PotassiumChannelCore
@testable import PotassiumCoreResources

@Test func languageRequestsAndResponses() throws {
    var options = CoreLanguagesOptions()
    options.page = 2
    options.perPage = 5
    let request = CoreResourcesRequests.languages(options: options)
    #expect(request.method == .get)
    #expect(request.path == "/1/languages")
    #expect(request.queryParameters.contains(.init(name: "page", value: .integer(2))))
    #expect(request.queryParameters.contains(.init(name: "per_page", value: .integer(5))))
    #expect(CoreResourcesRequests.language(languageID: 1).path == "/1/languages/1")
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .convertFromSnakeCase
    let page = try decoder.decode(PaginatedInfomaniakResponse<[CoreLanguage]>.self, from: Data(#"{"result":"success","data":[{"id":1,"name":"French","short_name":"F","locale":"fr_FR","short_locale":"fr"}],"page":2,"total":7}"#.utf8))
    #expect(page.page == 2)
    let languages = page.data
    #expect(languages.first?.shortLocale == "fr")
    let detail = try decoder.decode(InfomaniakResponse<CoreLanguage>.self, from: Data(#"{"result":"success","data":{"id":1,"name":"French","short_name":"F","locale":"fr_FR","short_locale":"fr"}}"#.utf8))
    #expect(detail.data == languages.first)
}
