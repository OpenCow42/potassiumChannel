import Foundation
import Testing
import PotassiumChannelCore
@testable import PotassiumCoreResources

@Test func coreResourceRoutes() {
    #expect(CoreResourcesRequests.accounts().path == "/1/accounts")
    #expect(CoreResourcesRequests.products(accountID: 2).path == "/1/accounts/2/products")
    #expect(CoreResourcesRequests.product(accountID: 2, productID: 3).path == "/1/accounts/2/products/3")
    #expect(CoreResourcesRequests.teamUserRoles(accountID: 2).path == "/1/accounts/2/ksuite/teams/users-teams")
    #expect(CoreResourcesRequests.accounts().method == .get)
}
@Test func coreResourceDecoding() throws {
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .convertFromSnakeCase
    let product = try decoder.decode(CoreProduct.self, from: Data(#"{"id":1,"service_id":3}"#.utf8))
    #expect(product.id == 1)
    #expect(product.serviceId == 3)
    #expect(product.name == nil)
    let value = try decoder.decode(CoreResourceValue.self, from: Data(#"[{"id":7},true,null]"#.utf8))
    #expect(value == .array([.object(["id": .number(7)]), .bool(true), .null]))
}
