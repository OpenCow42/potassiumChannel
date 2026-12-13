import Foundation
import PotassiumChannelCore

/// Options for global product discovery. Unset options are omitted from the request.
public struct CoreAllProductsOptions: Equatable, Sendable {
    public var with: String?
    public var accountID: Int?
    public var customerName: String?
    public var fqdn: String?
    public var internalName: String?
    public var productID: Int?
    public var serviceID: Int?
    public var serviceName: String?
    public var returnValue: String?
    public var limit: Int?
    public var skip: Int?
    public var page: Int?
    public var perPage: Int?
    public var orderBy: String?
    public var order: String?
    public var orderFor: [String: String]

    public init() {
        self.orderFor = [:]
    }

    var queryParameters: [QueryParameter] {
        var parameters: [QueryParameter] = []
        if let with { parameters.append(QueryParameter(name: "with", value: .string(with))) }
        if let accountID { parameters.append(QueryParameter(name: "account_id", value: .integer(accountID))) }
        if let customerName { parameters.append(QueryParameter(name: "customer_name", value: .string(customerName))) }
        if let fqdn { parameters.append(QueryParameter(name: "fqdn", value: .string(fqdn))) }
        if let internalName { parameters.append(QueryParameter(name: "internal_name", value: .string(internalName))) }
        if let productID { parameters.append(QueryParameter(name: "product_id", value: .integer(productID))) }
        if let serviceID { parameters.append(QueryParameter(name: "service_id", value: .integer(serviceID))) }
        if let serviceName { parameters.append(QueryParameter(name: "service_name", value: .string(serviceName))) }
        if let returnValue { parameters.append(QueryParameter(name: "return", value: .string(returnValue))) }
        if let limit { parameters.append(QueryParameter(name: "limit", value: .integer(limit))) }
        if let skip { parameters.append(QueryParameter(name: "skip", value: .integer(skip))) }
        if let page { parameters.append(QueryParameter(name: "page", value: .integer(page))) }
        if let perPage { parameters.append(QueryParameter(name: "per_page", value: .integer(perPage))) }
        if let orderBy { parameters.append(QueryParameter(name: "order_by", value: .string(orderBy))) }
        if let order { parameters.append(QueryParameter(name: "order", value: .string(order))) }
        for key in orderFor.keys.sorted() {
            if let value = orderFor[key] { parameters.append(QueryParameter(name: "order_for[\(key)]", value: .string(value))) }
        }
        return parameters
    }
}

/// Filters for products in the current account.
public struct CoreCurrentProductsOptions: Equatable, Sendable {
    public var with: String?
    public var customerName: String?
    public var internalName: String?
    public var name: String?
    public var excludedServiceIDs: [Int]?
    public var expirations: [String]?
    public var serviceIDs: [Int]?
    public var serviceNames: [String]?
    public var tags: [Int]?

    public init() {
    }

    var queryParameters: [QueryParameter] {
        var parameters: [QueryParameter] = []
        if let with { parameters.append(QueryParameter(name: "with", value: .string(with))) }
        if let customerName { parameters.append(QueryParameter(name: "filter[customer_name]", value: .string(customerName))) }
        if let internalName { parameters.append(QueryParameter(name: "filter[internal_name]", value: .string(internalName))) }
        if let name { parameters.append(QueryParameter(name: "filter[name]", value: .string(name))) }
        if let excludedServiceIDs { parameters.append(QueryParameter(name: "filter[excluded_service_ids][]", value: .integers(excludedServiceIDs))) }
        if let expirations { parameters.append(QueryParameter(name: "filter[expirations][]", value: .strings(expirations))) }
        if let serviceIDs { parameters.append(QueryParameter(name: "filter[service_ids][]", value: .integers(serviceIDs))) }
        if let serviceNames { parameters.append(QueryParameter(name: "filter[service_names][]", value: .strings(serviceNames))) }
        if let tags { parameters.append(QueryParameter(name: "filter[tags][]", value: .integers(tags))) }
        return parameters
    }
}

/// Global product response data, including the API's `return=total` form.
public enum CoreProductListData: Codable, Equatable, Sendable {
    case products([CoreProduct])
    case total(Int)

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let products = try? container.decode([CoreProduct].self) {
            self = .products(products)
        } else {
            self = .total(try container.decode(Int.self))
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .products(let products): try container.encode(products)
        case .total(let total): try container.encode(total)
        }
    }
}

extension CoreResourcesRequests {
    public static func allProducts(options: CoreAllProductsOptions = .init()) -> APIRequest<PaginatedInfomaniakResponse<CoreProductListData>> {
        APIRequest(method: .get, path: "/1/products", queryParameters: options.queryParameters)
    }

    public static func currentProducts(options: CoreCurrentProductsOptions = .init()) -> APIRequest<InfomaniakResponse<[CoreProduct]>> {
        APIRequest(method: .get, path: "/1/accounts/current/products", queryParameters: options.queryParameters)
    }
}

extension CoreResourcesService {
    public func allProducts(options: CoreAllProductsOptions = .init()) async throws -> PaginatedInfomaniakResponse<CoreProductListData> {
        try await client.send(CoreResourcesRequests.allProducts(options: options))
    }

    public func currentProducts(options: CoreCurrentProductsOptions = .init()) async throws -> InfomaniakResponse<[CoreProduct]> {
        try await client.send(CoreResourcesRequests.currentProducts(options: options))
    }
}
