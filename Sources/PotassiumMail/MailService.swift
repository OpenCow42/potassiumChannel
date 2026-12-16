import Foundation
import PotassiumChannelCore

/// A high-level service for Infomaniak Mail API operations.
public struct MailService: Sendable {
    private let client: InfomaniakAPIClient

    /// Creates a Mail service backed by an API client.
    public init(client: InfomaniakAPIClient) {
        self.client = client
    }

    /// Creates a Mail service for the default Infomaniak API host.
    public init(bearerToken: String) {
        self.client = InfomaniakAPIClient(
            configuration: APIClientConfiguration(bearerToken: bearerToken)
        )
    }

    /// Creates a Mail service for the default Infomaniak Mail application API host.
    public static func mailHost(bearerToken: String) -> MailService {
        MailService(
            client: InfomaniakAPIClient(
                configuration: APIClientConfiguration(
                    baseURL: APIClientConfiguration.defaultMailBaseURL,
                    bearerToken: bearerToken
                )
            )
        )
    }

    /// Lists mailboxes for a mail hosting service.
    public func listMailboxes(
        mailHostingId: Int,
        options: ListMailboxesOptions = ListMailboxesOptions()
    ) async throws -> PaginatedInfomaniakResponse<[MailMailbox]> {
        try await client.send(MailRequests.listMailboxes(mailHostingId: mailHostingId, options: options))
    }

    /// Lists account names for a mail hosting service.
    public func listMailHostingAccounts(mailHostingId: Int) async throws -> InfomaniakResponse<MailHostingAccounts> {
        try await client.send(MailRequests.listMailHostingAccounts(mailHostingId: mailHostingId))
    }

    /// Reads one mailbox settings payload for a mail hosting service.
    public func getMailbox(mailHostingId: Int, mailboxName: String) async throws -> InfomaniakResponse<MailMailbox> {
        try await client.send(MailRequests.getMailbox(mailHostingId: mailHostingId, mailboxName: mailboxName))
    }

    /// Lists aliases for a mailbox in a mail hosting service.
    public func listMailboxAliases(mailHostingId: Int, mailboxName: String) async throws -> InfomaniakResponse<MailboxAliases> {
        try await client.send(MailRequests.listMailboxAliases(mailHostingId: mailHostingId, mailboxName: mailboxName))
    }

    /// Lists forwarding settings for a mailbox in a mail hosting service.
    public func listMailboxForwarding(mailHostingId: Int, mailboxName: String) async throws -> InfomaniakResponse<MailboxForwarding> {
        try await client.send(MailRequests.listMailboxForwarding(mailHostingId: mailHostingId, mailboxName: mailboxName))
    }

    /// Adds one alias to a mailbox for a mail hosting service.
    public func addMailboxAlias(mailHostingId: Int, mailboxName: String, alias: String) async throws -> InfomaniakResponse<Bool> {
        try await client.send(MailRequests.addMailboxAlias(mailHostingId: mailHostingId, mailboxName: mailboxName, alias: alias))
    }

    /// Adds one forwarding address to a mailbox for a mail hosting service.
    public func addMailboxForwarding(
        mailHostingId: Int,
        mailboxName: String,
        redirectAddress: String
    ) async throws -> InfomaniakResponse<CreatedMailboxForwarding> {
        try await client.send(MailRequests.addMailboxForwarding(mailHostingId: mailHostingId, mailboxName: mailboxName, redirectAddress: redirectAddress))
    }

    /// Removes one alias from a mailbox for a mail hosting service.
    public func deleteMailboxAlias(mailHostingId: Int, mailboxName: String, alias: String) async throws -> InfomaniakResponse<Bool> {
        try await client.send(MailRequests.deleteMailboxAlias(mailHostingId: mailHostingId, mailboxName: mailboxName, alias: alias))
    }

    /// Removes one forwarding address from a mailbox for a mail hosting service.
    public func deleteMailboxForwarding(mailHostingId: Int, mailboxName: String, redirectAddress: String) async throws -> InfomaniakResponse<Bool> {
        try await client.send(MailRequests.deleteMailboxForwarding(mailHostingId: mailHostingId, mailboxName: mailboxName, redirectAddress: redirectAddress))
    }

    /// Lists mailboxes available to the authenticated user.
    public func listUserMailboxes(includedResources: String? = "unseen,aliases") async throws -> InfomaniakResponse<[UserMailbox]> {
        try await client.send(MailRequests.listUserMailboxes(includedResources: includedResources))
    }

    /// Lists folders for a mailbox.
    public func listFolders(mailboxUUID: String, includedResources: String? = "ik-static") async throws -> InfomaniakResponse<[MailFolder]> {
        try await client.send(MailRequests.listFolders(mailboxUUID: mailboxUUID, includedResources: includedResources))
    }

    /// Lists threads/messages for a mailbox folder.
    public func listThreads(
        mailboxUUID: String,
        folderId: String,
        options: ListMailThreadsOptions = ListMailThreadsOptions()
    ) async throws -> InfomaniakResponse<MailThreadList> {
        try await client.send(MailRequests.listThreads(mailboxUUID: mailboxUUID, folderId: folderId, options: options))
    }

    /// Reads quota information for a discovered mailbox.
    public func getMailboxQuota(
        mailbox: String,
        productId: Int,
        options: GetMailboxQuotaOptions = GetMailboxQuotaOptions()
    ) async throws -> InfomaniakResponse<MailboxQuota> {
        try await client.send(MailRequests.getMailboxQuota(mailbox: mailbox, productId: productId, options: options))
    }



    /// Saves a new draft for a mailbox.
    public func createDraft(mailboxUUID: String, payload: MailDraftPayload) async throws -> InfomaniakResponse<MailDraft> {
        try await client.send(MailRequests.createDraft(mailboxUUID: mailboxUUID, payload: payload))
    }

    /// Updates or sends an existing draft for a mailbox.
    public func updateDraft(mailboxUUID: String, draftUUID: String, payload: MailDraftPayload) async throws -> InfomaniakResponse<MailDraft> {
        try await client.send(MailRequests.updateDraft(mailboxUUID: mailboxUUID, draftUUID: draftUUID, payload: payload))
    }

    /// Reads a saved draft for a mailbox.
    public func getDraft(mailboxUUID: String, draftUUID: String) async throws -> InfomaniakResponse<MailDraft> {
        try await client.send(MailRequests.getDraft(mailboxUUID: mailboxUUID, draftUUID: draftUUID))
    }

    /// Deletes a saved draft for a mailbox.
    public func deleteDraft(mailboxUUID: String, draftUUID: String) async throws -> InfomaniakResponse<MailJSONValue> {
        try await client.send(MailRequests.deleteDraft(mailboxUUID: mailboxUUID, draftUUID: draftUUID))
    }

    /// Schedules a saved draft resource.
    public func scheduleDraft(draftResource: String, scheduleDate: String) async throws -> InfomaniakResponse<MailDraftSchedule> {
        try await client.send(MailRequests.scheduleDraft(draftResource: draftResource, scheduleDate: scheduleDate))
    }

    /// Removes a scheduled send and moves it back to drafts.
    public func deleteSchedule(scheduleAction: String) async throws -> InfomaniakResponse<MailJSONValue> {
        try await client.send(MailRequests.deleteSchedule(scheduleAction: scheduleAction))
    }

    /// Cancels a delayed send action.
    public func cancelSend(cancelSendResource: String) async throws -> InfomaniakResponse<MailJSONValue> {
        try await client.send(MailRequests.cancelSend(cancelSendResource: cancelSendResource))
    }

    /// Reads a message from a returned message resource path.
    public func getMessage(
        resource: String,
        options: GetMailMessageOptions = GetMailMessageOptions()
    ) async throws -> InfomaniakResponse<MailMessage> {
        try await client.send(MailRequests.getMessage(resource: resource, options: options))
    }

    /// Moves messages between mailbox folders.
    public func moveMessages(
        mailboxUUID: String,
        uids: [String],
        destinationFolderId: String
    ) async throws -> InfomaniakResponse<MailMoveResult> {
        try await client.send(MailRequests.moveMessages(
            mailboxUUID: mailboxUUID,
            payload: MailMoveMessagesPayload(uids: uids, to: destinationFolderId)
        ))
    }

    /// Reads the current my kSuite with optional mailbox details.
    public func currentMyKSuite(includedResources: String? = "mail") async throws -> InfomaniakResponse<CurrentMyKSuite> {
        try await client.send(MailRequests.currentMyKSuite(includedResources: includedResources))
    }
}

extension MailService {
    public func checkMailboxPermission(mailboxes: [[String]], permission: String) async throws -> InfomaniakResponse<Bool> {
        try await client.send(MailRequests.checkMailboxPermission(mailboxes: mailboxes, permission: permission))
    }
    public func listEmailSnippets(mailHostingId: Int, mailboxName: String, includedResources: String? = nil, page: Int? = nil, perPage: Int? = nil, order: String? = nil, orderBy: [String] = [], orderFor: [String: String] = [:]) async throws -> PaginatedInfomaniakResponse<[MailJSONValue]> {
        try await client.send(MailRequests.listEmailSnippets(mailHostingId: mailHostingId, mailboxName: mailboxName, includedResources: includedResources, page: page, perPage: perPage, order: order, orderBy: orderBy, orderFor: orderFor))
    }
    public func mailboxLogsHaveAccess(mailHostingId: Int, mailboxName: String) async throws -> InfomaniakResponse<Bool> {
        try await client.send(MailRequests.mailboxLogsHaveAccess(mailHostingId: mailHostingId, mailboxName: mailboxName))
    }
    public func listMailboxLogs(mailHostingId: Int, mailboxName: String, way: String, startAt: Int, endAt: Int, options: MailLogOptions = .init()) async throws -> InfomaniakResponse<[MailJSONValue]> {
        try await client.send(MailRequests.listMailboxLogs(mailHostingId: mailHostingId, mailboxName: mailboxName, way: way, startAt: startAt, endAt: endAt, options: options))
    }
    public func getMailboxLogStatus(mailHostingId: Int, mailboxName: String, way: String, messageId: String, date: Int? = nil, email: String? = nil, page: Int? = nil, perPage: Int? = nil) async throws -> InfomaniakResponse<MailJSONValue> {
        try await client.send(MailRequests.getMailboxLogStatus(mailHostingId: mailHostingId, mailboxName: mailboxName, way: way, messageId: messageId, date: date, email: email, page: page, perPage: perPage))
    }
}

extension MailService {
    /// Lists the recursive folder tree on the Mail application host.
    public func listFolderTree(
        mailboxUUID: String,
        includedResources: String? = "ik-static"
    ) async throws -> InfomaniakResponse<[MailFolderNode]> {
        try await client.send(MailRequests.listFolderTree(mailboxUUID: mailboxUUID, includedResources: includedResources))
    }

    /// Adds a folder at the root or under an existing folder path on the Mail application host.
    public func createFolder(
        mailboxUUID: String,
        name: String,
        parentPath: String? = nil
    ) async throws -> InfomaniakResponse<MailFolderNode> {
        try await client.send(MailRequests.createFolder(mailboxUUID: mailboxUUID, name: name, parentPath: parentPath))
    }

    /// Renames a folder identified by its server ID on the Mail application host.
    public func renameFolder(
        mailboxUUID: String,
        folderId: String,
        name: String
    ) async throws -> InfomaniakResponse<MailFolderNode> {
        try await client.send(MailRequests.renameFolder(mailboxUUID: mailboxUUID, folderId: folderId, name: name))
    }

    /// Moves a folder under the destination folder identified by its server ID on the Mail application host.
    public func moveFolder(
        mailboxUUID: String,
        folderId: String,
        destinationFolderId: String
    ) async throws -> InfomaniakResponse<MailFolderNode> {
        try await client.send(MailRequests.moveFolder(mailboxUUID: mailboxUUID, folderId: folderId, destinationFolderId: destinationFolderId))
    }

    /// Deletes the identified folder on the Mail application host.
    public func deleteFolder(
        mailboxUUID: String,
        folderId: String
    ) async throws -> InfomaniakResponse<Bool> {
        try await client.send(MailRequests.deleteFolder(mailboxUUID: mailboxUUID, folderId: folderId))
    }
}

extension MailService {
    /// Lists the folder names the filtering API accepts on the public API host.
    public func listMailboxFilterFolders(
        mailHostingId: Int,
        mailboxName: String
    ) async throws -> InfomaniakResponse<MailboxFilterFolders> {
        try await client.send(MailRequests.listMailboxFilterFolders(mailHostingId: mailHostingId, mailboxName: mailboxName))
    }

    /// Reads the active filtering mode, standard rules, and advanced scripts on the public API host.
    public func listMailboxFilters(
        mailHostingId: Int,
        mailboxName: String
    ) async throws -> InfomaniakResponse<MailboxFilterConfiguration> {
        try await client.send(MailRequests.listMailboxFilters(mailHostingId: mailHostingId, mailboxName: mailboxName))
    }

    /// Adds one standard rule.
    public func createMailboxFilter(
        mailHostingId: Int,
        mailboxName: String,
        payload: MailFilterPayload
    ) async throws -> InfomaniakResponse<Bool> {
        try await client.send(MailRequests.createMailboxFilter(mailHostingId: mailHostingId, mailboxName: mailboxName, payload: payload))
    }

    /// Updates the standard rule identified by its previous name.
    public func updateMailboxFilter(
        mailHostingId: Int,
        mailboxName: String,
        oldName: String,
        payload: MailFilterPayload
    ) async throws -> InfomaniakResponse<Bool> {
        try await client.send(MailRequests.updateMailboxFilter(mailHostingId: mailHostingId, mailboxName: mailboxName, oldName: oldName, payload: payload))
    }

    /// Deletes one named standard rule.
    public func deleteMailboxFilter(
        mailHostingId: Int,
        mailboxName: String,
        name: String
    ) async throws -> InfomaniakResponse<Bool> {
        try await client.send(MailRequests.deleteMailboxFilter(mailHostingId: mailHostingId, mailboxName: mailboxName, name: name))
    }

    /// Enables or disables one standard rule.
    public func setMailboxFilterActivation(
        mailHostingId: Int,
        mailboxName: String,
        name: String,
        isEnabled: Bool
    ) async throws -> InfomaniakResponse<Bool> {
        try await client.send(MailRequests.setMailboxFilterActivation(mailHostingId: mailHostingId, mailboxName: mailboxName, name: name, isEnabled: isEnabled))
    }

    /// Sets the execution order using the complete list of standard rule names.
    public func reorderMailboxFilters(
        mailHostingId: Int,
        mailboxName: String,
        order: [String]
    ) async throws -> InfomaniakResponse<Bool> {
        try await client.send(MailRequests.reorderMailboxFilters(mailHostingId: mailHostingId, mailboxName: mailboxName, order: order))
    }

    /// Adds one advanced Sieve script.
    public func createMailboxSieveScript(
        mailHostingId: Int,
        mailboxName: String,
        payload: MailSieveScriptPayload
    ) async throws -> InfomaniakResponse<Bool> {
        try await client.send(MailRequests.createMailboxSieveScript(mailHostingId: mailHostingId, mailboxName: mailboxName, payload: payload))
    }

    /// Updates the advanced Sieve script identified by its previous name.
    public func updateMailboxSieveScript(
        mailHostingId: Int,
        mailboxName: String,
        oldName: String,
        payload: MailSieveScriptPayload
    ) async throws -> InfomaniakResponse<Bool> {
        try await client.send(MailRequests.updateMailboxSieveScript(mailHostingId: mailHostingId, mailboxName: mailboxName, oldName: oldName, payload: payload))
    }

    /// Deletes one named advanced Sieve script.
    public func deleteMailboxSieveScript(
        mailHostingId: Int,
        mailboxName: String,
        name: String
    ) async throws -> InfomaniakResponse<Bool> {
        try await client.send(MailRequests.deleteMailboxSieveScript(mailHostingId: mailHostingId, mailboxName: mailboxName, name: name))
    }

    /// Enables or disables one advanced Sieve script.
    public func setMailboxSieveScriptActivation(
        mailHostingId: Int,
        mailboxName: String,
        name: String,
        isEnabled: Bool
    ) async throws -> InfomaniakResponse<Bool> {
        try await client.send(MailRequests.setMailboxSieveScriptActivation(mailHostingId: mailHostingId, mailboxName: mailboxName, name: name, isEnabled: isEnabled))
    }
}
