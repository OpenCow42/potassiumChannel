import PotassiumChannelCore

extension MailService {
    /// Reads the mailbox's standard rules, scripts, and templates.
    public func listMailboxFilters(
        mailHostingId: Int,
        mailboxName: String
    ) async throws -> InfomaniakResponse<MailFilterConfiguration> {
        try await client.send(MailRequests.listMailboxFilters(mailHostingId: mailHostingId, mailboxName: mailboxName))
    }

    /// Adds a standard mailbox rule.
    public func createMailboxFilter(
        mailHostingId: Int,
        mailboxName: String,
        payload: MailFilterInput
    ) async throws -> InfomaniakResponse<Bool> {
        try await client.send(MailRequests.createMailboxFilter(
            mailHostingId: mailHostingId, mailboxName: mailboxName, payload: payload
        ))
    }

    /// Replaces the settings of a standard mailbox rule.
    public func updateMailboxFilter(
        mailHostingId: Int,
        mailboxName: String,
        payload: MailFilterUpdate
    ) async throws -> InfomaniakResponse<Bool> {
        try await client.send(MailRequests.updateMailboxFilter(
            mailHostingId: mailHostingId, mailboxName: mailboxName, payload: payload
        ))
    }

    /// Removes a standard mailbox rule.
    public func deleteMailboxFilter(
        mailHostingId: Int,
        mailboxName: String,
        name: String
    ) async throws -> InfomaniakResponse<Bool> {
        try await client.send(MailRequests.deleteMailboxFilter(
            mailHostingId: mailHostingId, mailboxName: mailboxName, name: name
        ))
    }

    /// Enables or disables a standard mailbox rule.
    public func setMailboxFilterActivation(
        mailHostingId: Int,
        mailboxName: String,
        name: String,
        isEnabled: Bool
    ) async throws -> InfomaniakResponse<Bool> {
        try await client.send(MailRequests.setMailboxFilterActivation(
            mailHostingId: mailHostingId, mailboxName: mailboxName, name: name, isEnabled: isEnabled
        ))
    }

    /// Sets the order of the mailbox's standard rules by name.
    public func reorderMailboxFilters(
        mailHostingId: Int,
        mailboxName: String,
        order: [String]
    ) async throws -> InfomaniakResponse<Bool> {
        try await client.send(MailRequests.reorderMailboxFilters(
            mailHostingId: mailHostingId, mailboxName: mailboxName, order: order
        ))
    }

    /// Adds an advanced Sieve script.
    public func createMailboxFilterScript(
        mailHostingId: Int,
        mailboxName: String,
        payload: MailFilterScriptCreate
    ) async throws -> InfomaniakResponse<Bool> {
        try await client.send(MailRequests.createMailboxFilterScript(
            mailHostingId: mailHostingId, mailboxName: mailboxName, payload: payload
        ))
    }

    /// Updates an advanced Sieve script.
    public func updateMailboxFilterScript(
        mailHostingId: Int,
        mailboxName: String,
        payload: MailFilterScriptUpdate
    ) async throws -> InfomaniakResponse<Bool> {
        try await client.send(MailRequests.updateMailboxFilterScript(
            mailHostingId: mailHostingId, mailboxName: mailboxName, payload: payload
        ))
    }

    /// Removes an advanced Sieve script.
    public func deleteMailboxFilterScript(
        mailHostingId: Int,
        mailboxName: String,
        name: String
    ) async throws -> InfomaniakResponse<Bool> {
        try await client.send(MailRequests.deleteMailboxFilterScript(
            mailHostingId: mailHostingId, mailboxName: mailboxName, name: name
        ))
    }

    /// Enables or disables an advanced Sieve script.
    public func setMailboxFilterScriptActivation(
        mailHostingId: Int,
        mailboxName: String,
        name: String,
        isEnabled: Bool
    ) async throws -> InfomaniakResponse<Bool> {
        try await client.send(MailRequests.setMailboxFilterScriptActivation(
            mailHostingId: mailHostingId, mailboxName: mailboxName, name: name, isEnabled: isEnabled
        ))
    }

    /// Lists folder names and their mailbox roles.
    public func listMailboxFilterFolders(
        mailHostingId: Int,
        mailboxName: String
    ) async throws -> InfomaniakResponse<MailFilterFolders> {
        try await client.send(MailRequests.listMailboxFilterFolders(mailHostingId: mailHostingId, mailboxName: mailboxName))
    }
}
