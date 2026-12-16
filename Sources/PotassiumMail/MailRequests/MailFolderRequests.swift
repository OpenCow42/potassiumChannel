import Foundation
import PotassiumChannelCore

/// A response to deletion of a mailbox folder.
public struct MailFolderDeletionResponse: Codable, Equatable, Sendable {
    /// The API result marker.
    public let result: String

    /// Additional deletion data, when returned by the Mail host.
    public let data: MailJSONValue?

    /// Creates a deletion response.
    public init(result: String, data: MailJSONValue? = nil) {
        self.result = result
        self.data = data
    }
}

/// Errors that prevent constructing a mailbox folder request.
public enum MailFolderRequestError: Error, Equatable, Sendable {
    /// The mailbox or folder identifier cannot be represented as a path segment.
    case invalidIdentifier
}

extension MailRequests {
    /// Creates a request to add a root or nested folder on the Mail application host.
    public static func createFolder(
        mailboxUUID: String,
        name: String,
        parentPath: String? = nil
    ) throws -> APIRequest<InfomaniakResponse<MailFolder>> {
        let payload = MailFolderNamePayload(name: name, path: parentPath)
        return APIRequest(method: .post, path: try folderPath(mailboxUUID: mailboxUUID), body: try JSONEncoder().encode(payload))
    }

    /// Creates a request to rename a folder in its current parent on the Mail application host.
    public static func renameFolder(
        mailboxUUID: String,
        folderId: String,
        name: String
    ) throws -> APIRequest<InfomaniakResponse<MailFolder>> {
        let payload = MailFolderNamePayload(name: name, path: nil)
        return APIRequest(
            method: .post,
            path: try folderPath(mailboxUUID: mailboxUUID, folderId: folderId) + "/rename",
            body: try JSONEncoder().encode(payload)
        )
    }

    /// Creates a request to move a folder to a different parent on the Mail application host.
    public static func moveFolder(
        mailboxUUID: String,
        folderId: String,
        parentId: String
    ) throws -> APIRequest<InfomaniakResponse<MailFolder>> {
        return APIRequest(
            method: .post,
            path: try folderPath(mailboxUUID: mailboxUUID, folderId: folderId) + "/move",
            body: try JSONEncoder().encode(MailFolderMovePayload(to: parentId))
        )
    }

    /// Creates a request to delete a folder on the Mail application host.
    public static func deleteFolder(
        mailboxUUID: String,
        folderId: String
    ) throws -> APIRequest<MailFolderDeletionResponse> {
        APIRequest(method: .delete, path: try folderPath(mailboxUUID: mailboxUUID, folderId: folderId))
    }

    /// Builds the mailbox folder collection or resource path from opaque identifiers.
    private static func folderPath(mailboxUUID: String, folderId: String? = nil) throws -> String {
        let collection = "/api/mail/\(try folderPathComponent(mailboxUUID))/folder"
        guard let folderId else { return collection }
        return collection + "/" + (try folderPathComponent(folderId))
    }

    /// Encodes a single path segment before it is joined to the endpoint.
    private static func folderPathComponent(_ value: String) throws -> String {
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-._~"))
        guard !value.isEmpty, value != ".", value != "..",
              value.rangeOfCharacter(from: .controlCharacters) == nil,
              let encoded = value.addingPercentEncoding(withAllowedCharacters: allowed) else {
            throw MailFolderRequestError.invalidIdentifier
        }
        return encoded
    }
}

/// Parameters shared by folder creation and rename requests.
private struct MailFolderNamePayload: Encodable {
    /// The new folder name.
    let name: String

    /// The parent path for nested creation, when specified.
    let path: String?
}

/// Parameters for moving a folder to a different parent.
private struct MailFolderMovePayload: Encodable {
    /// The destination folder identifier expected by the Mail host.
    let to: String
}

extension MailService {
    /// Creates a folder on the Mail application host, optionally under a parent path.
    public func createFolder(
        mailboxUUID: String,
        name: String,
        parentPath: String? = nil
    ) async throws -> InfomaniakResponse<MailFolder> {
        try await client.send(MailRequests.createFolder(mailboxUUID: mailboxUUID, name: name, parentPath: parentPath))
    }

    /// Renames a folder in place on the Mail application host.
    public func renameFolder(
        mailboxUUID: String,
        folderId: String,
        name: String
    ) async throws -> InfomaniakResponse<MailFolder> {
        try await client.send(MailRequests.renameFolder(mailboxUUID: mailboxUUID, folderId: folderId, name: name))
    }

    /// Moves a folder to a different parent on the Mail application host.
    public func moveFolder(
        mailboxUUID: String,
        folderId: String,
        parentId: String
    ) async throws -> InfomaniakResponse<MailFolder> {
        try await client.send(MailRequests.moveFolder(mailboxUUID: mailboxUUID, folderId: folderId, parentId: parentId))
    }

    /// Deletes a folder on the Mail application host.
    public func deleteFolder(mailboxUUID: String, folderId: String) async throws -> MailFolderDeletionResponse {
        let request = try MailRequests.deleteFolder(mailboxUUID: mailboxUUID, folderId: folderId)
        let data = try await client.sendData(request)
        guard !data.isEmpty else { return MailFolderDeletionResponse(result: "success") }
        return try JSONDecoder().decode(MailFolderDeletionResponse.self, from: data)
    }
}
