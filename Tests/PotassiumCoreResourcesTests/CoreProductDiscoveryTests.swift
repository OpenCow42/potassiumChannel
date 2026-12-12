import Foundation
import Testing
import PotassiumChannelCore
@testable import PotassiumCoreResources

@Test func productDiscoveryRequests() {
    var all = CoreAllProductsOptions()
    all.accountID = 7
    all.page = 2
    all.perPage = 20
    all.serviceName = "drive"
    all.orderFor = ["name": "desc"]
    let global = CoreResourcesRequests.allProducts(options: all)
    #expect(global.method == .get)
    #expect(global.path == "/1/products")
    #expect(global.queryParameters.contains(QueryParameter(name: "account_id", value: .integer(7))))
    #expect(global.queryParameters.contains(QueryParameter(name: "per_page", value: .integer(20))))
    #expect(global.queryParameters.contains(QueryParameter(name: "order_for[name]", value: .string("desc"))))
    #expect(CoreResourcesRequests.allProducts().queryParameters.isEmpty)

    var current = CoreCurrentProductsOptions()
    current.serviceIDs = [1, 2]
    current.name = "example"
    let request = CoreResourcesRequests.currentProducts(options: current)
    #expect(request.path == "/1/accounts/current/products")
    #expect(request.queryParameters.contains(QueryParameter(name: "filter[service_ids][]", value: .integers([1, 2]))))
    #expect(request.queryParameters.contains(QueryParameter(name: "filter[name]", value: .string("example"))))
}

@Test func productDiscoveryResponseShapes() throws {
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .convertFromSnakeCase
    let page = try decoder.decode(PaginatedInfomaniakResponse<CoreProductListData>.self, from: Data(#"{"result":"success","data":[{"id":1,"service_name":"drive","customer_name":"Work","internal_name":null}],"page":2,"total":3}"#.utf8))
    #expect(page.page == 2)
    guard case .products(let products) = page.data else {
        Issue.record("Expected product array")
        return
    }
    #expect(products.first?.serviceName == "drive")
    #expect(products.first?.customerName == "Work")
    let total = try decoder.decode(PaginatedInfomaniakResponse<CoreProductListData>.self, from: Data(#"{"result":"success","data":3}"#.utf8))
    #expect(total.data == .total(3))
}

@Test func currentProductFilterURLItems() async throws {
    var options = CoreCurrentProductsOptions()
    options.serviceIDs = [1, 2]
    let client = InfomaniakAPIClient(configuration: .init(bearerToken: "fixture"))
    let request = try await client.makeURLRequest(for: CoreResourcesRequests.currentProducts(options: options))
    let url = try #require(request.url)
    let items = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems)
    #expect(items.map(\.name) == ["filter[service_ids][]", "filter[service_ids][]"])
    #expect(items.compactMap(\.value) == ["1", "2"])
}
