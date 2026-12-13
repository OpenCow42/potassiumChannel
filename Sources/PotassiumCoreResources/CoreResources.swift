import Foundation
import PotassiumChannelCore

/// JSON data for endpoints whose published schema does not describe the payload.
public enum CoreResourceValue: Codable, Equatable, Sendable {
    case object([String: Self])
    case array([Self])
    case string(String)
    case number(Double)
    case bool(Bool)
    case null
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self = .null
        } else if let value = try? container.decode(Bool.self) {
            self = .bool(value)
        } else if let value = try? container.decode(String.self) {
            self = .string(value)
        } else if let value = try? container.decode(Double.self) {
            self = .number(value)
        } else if let value = try? container.decode([Self].self) {
            self = .array(value)
        } else {
            self = .object(try container.decode([String: Self].self))
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .null:
            try container.encodeNil()
        case .bool(let value):
            try container.encode(value)
        case .string(let value):
            try container.encode(value)
        case .number(let value):
            try container.encode(value)
        case .array(let value):
            try container.encode(value)
        case .object(let value):
            try container.encode(value)
        }
    }
}

/// An account visible to the authenticated user.
public struct CoreAccount: Codable, Equatable, Sendable {
    public let id: Int
    public let name: String?
    public let ksuiteId: Int?
}

/// A product associated with an account. Properties may be omitted by the API.
public struct CoreProduct: Codable, Equatable, Sendable {
    public let id: Int?
    public let accountId: Int?
    public let serviceId: Int?
    public let productId: Int?
    public let name: String?
    public let serviceName: String?
    public let customerName: String?
    public let internalName: String?
    public let uniqueId: Int?
    public let expiredAt: Int?
    public let createdAt: Int?
    public let status: String?
    public let teams: CoreResourceValue?
    public let users: CoreResourceValue?
}

public enum CoreResourcesRequests {
    public static func accounts() -> APIRequest<InfomaniakResponse<[CoreAccount]>> {
        APIRequest(method: .get, path: "/1/accounts")
    }
    public static func products(accountID: Int) -> APIRequest<InfomaniakResponse<[CoreProduct]>> {
        APIRequest(method: .get, path: "/1/accounts/\(accountID)/products")
    }
    public static func product(accountID: Int, productID: Int) -> APIRequest<InfomaniakResponse<CoreProduct>> {
        APIRequest(method: .get, path: "/1/accounts/\(accountID)/products/\(productID)")
    }
    public static func teamUserRoles(accountID: Int) -> APIRequest<InfomaniakResponse<CoreResourceValue>> {
        APIRequest(method: .get, path: "/1/accounts/\(accountID)/ksuite/teams/users-teams")
    }
}

public struct CoreResourcesService: Sendable {
    let client: InfomaniakAPIClient
    public init(client: InfomaniakAPIClient) {
        self.client = client
    }
    public init(bearerToken: String) {
        self.init(client: InfomaniakAPIClient(configuration: .init(bearerToken: bearerToken)))
    }
    public func accounts() async throws -> InfomaniakResponse<[CoreAccount]> {
        try await client.send(CoreResourcesRequests.accounts())
    }
    public func products(accountID: Int) async throws -> InfomaniakResponse<[CoreProduct]> {
        try await client.send(CoreResourcesRequests.products(accountID: accountID))
    }
    public func product(accountID: Int, productID: Int) async throws -> InfomaniakResponse<CoreProduct> {
        try await client.send(CoreResourcesRequests.product(accountID: accountID, productID: productID))
    }
    public func teamUserRoles(accountID: Int) async throws -> InfomaniakResponse<CoreResourceValue> {
        try await client.send(CoreResourcesRequests.teamUserRoles(accountID: accountID))
    }
}
