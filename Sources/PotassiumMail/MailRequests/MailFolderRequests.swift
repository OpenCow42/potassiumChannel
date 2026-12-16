import Foundation
import PotassiumChannelCore

extension MailRequests {
    /// Creates a request that lists the recursive Mail application folder tree.
    public static func listFolderTree(
        mailboxUUID: String,
        includedResources: String? = "ik-static"
    ) throws -> APIRequest<InfomaniakResponse<[MailFolderNode]>> {
        let path = try folderPath(mailboxUUID: mailboxUUID)
        let query = includedResources.map { [QueryParameter(name: "with", value: .string($0))] } ?? []
        return APIRequest(method: .get, path: path, queryParameters: query)
    }

    /// Creates a request that adds a folder at the root or under an existing folder path.
    public static func createFolder(
        mailboxUUID: String,
        name: String,
        parentPath: String? = nil
    ) throws -> APIRequest<InfomaniakResponse<MailFolderNode>> {
        struct Body: Encodable {
            let name: String
            let path: String?
        }
        let path = try folderPath(mailboxUUID: mailboxUUID)
        let body = try JSONEncoder().encode(Body(name: name, path: parentPath))
        return APIRequest(method: .post, path: path, body: body)
    }

    /// Creates a request that renames the folder identified by its server ID.
    public static func renameFolder(
        mailboxUUID: String,
        folderId: String,
        name: String
    ) throws -> APIRequest<InfomaniakResponse<MailFolderNode>> {
        struct Body: Encodable {
            let name: String
        }
        let path = try folderPath(mailboxUUID: mailboxUUID, folderId: folderId)
        let body = try JSONEncoder().encode(Body(name: name))
        return APIRequest(method: .post, path: path + "/rename", body: body)
    }

    /// Creates a request that moves a folder under the destination folder identified by its server ID.
    public static func moveFolder(
        mailboxUUID: String,
        folderId: String,
        destinationFolderId: String
    ) throws -> APIRequest<InfomaniakResponse<MailFolderNode>> {
        struct Body: Encodable {
            let to: String
        }
        let path = try folderPath(mailboxUUID: mailboxUUID, folderId: folderId)
        let body = try JSONEncoder().encode(Body(to: destinationFolderId))
        return APIRequest(method: .post, path: path + "/move", body: body)
    }

    /// Creates a request that deletes the folder identified by its server ID.
    public static func deleteFolder(
        mailboxUUID: String,
        folderId: String
    ) throws -> APIRequest<InfomaniakResponse<Bool>> {
        APIRequest(method: .delete, path: try folderPath(mailboxUUID: mailboxUUID, folderId: folderId))
    }

    /// Builds the Mail application path for the tree or a specific folder.
    private static func folderPath(mailboxUUID: String, folderId: String? = nil) throws -> String {
        let mailbox = try mailOrganizationPathComponent(mailboxUUID, argument: "mailboxUUID")
        let path = "/api/mail/\(mailbox)/folder"
        guard let folderId else {
            return path
        }
        let folder = try mailOrganizationPathComponent(folderId, argument: "folderId")
        return path + "/\(folder)"
    }
}
