import Observation

@MainActor
@Observable
final class DirectConversationViewModel {
    private(set) var conversation: ConversationResponseDTO?
    private(set) var messages: [MessageResponseDTO] = []
    private(set) var historyPage: MessagePageResponseDTO?
    private(set) var hasLoadedHistory = false
    private(set) var isLoading = false
    private(set) var isLoadingOlderMessages = false
    private(set) var loadError: String?
    private(set) var olderLoadError: String?

    private var loadedPageSize: Int?
    private let contactID: String?
    private let requestExecutor: AuthenticatedRequestExecutor
    private let service: ConversationService

    init(
        contactID: String,
        requestExecutor: AuthenticatedRequestExecutor,
        service: ConversationService? = nil
    ) {
        self.contactID = contactID
        self.requestExecutor = requestExecutor
        self.service = service ?? ConversationService()
    }

    init(
        conversation: ConversationResponseDTO,
        requestExecutor: AuthenticatedRequestExecutor
    ) {
        self.conversation = conversation
        self.contactID = nil
        self.requestExecutor = requestExecutor
        self.service = ConversationService()
    }

    var title: String {
        guard let conversation else { return AppText.Chat.title }
        return PersonNameFormatter.displayName(
            username: conversation.otherUsername ?? AppText.Chat.title,
            firstName: conversation.otherFirstName,
            lastName: conversation.otherLastName
        )
    }

    var isHistoryRequestRunning: Bool {
        isLoading || isLoadingOlderMessages
    }

    // Load any history page; a missing cursor replaces history, otherwise prepend.
    func loadMessageHistory(
        cursor: String?,
        pageSize: Int = MessageHistoryConstants.pageSize
    ) async -> Bool {
        guard !Task.isCancelled, !isHistoryRequestRunning else { return false }
        if let cursor {
            guard hasLoadedHistory, conversation != nil,
                  historyPage?.hasMore == true,
                  historyPage?.nextCursor == cursor,
                  loadedPageSize == pageSize else { return false }
        }

        let isOlderPage = cursor != nil
        isLoading = !isOlderPage
        isLoadingOlderMessages = isOlderPage
        if isOlderPage {
            olderLoadError = nil
        } else {
            loadError = nil
        }
        defer {
            isLoading = false
            isLoadingOlderMessages = false
        }

        do {
            let openedConversation = try await getOrCreateConversation()
            let page = try await fetchValidatedHistoryPage(
                conversationID: openedConversation.id,
                cursor: cursor,
                pageSize: pageSize
            )
            try Task.checkCancellation()
            let incoming = uniqueMessagesInReadingOrder(page.items)

            if isOlderPage {
                let incomingByID = Dictionary(
                    incoming.map { ($0.id, $0) },
                    uniquingKeysWith: { _, latest in latest }
                )
                let existingIDs = Set(messages.map(\.id))
                let earlier = incoming.filter { !existingIDs.contains($0.id) }
                messages = earlier + messages.map { incomingByID[$0.id] ?? $0 }
            } else {
                messages = incoming
                olderLoadError = nil
            }
            historyPage = page
            loadedPageSize = pageSize
            hasLoadedHistory = true
            return true
        } catch AuthError.sessionChanged {
            return false
        } catch {
            guard !Task.isCancelled else { return false }
            if isOlderPage {
                olderLoadError = AppText.Chat.olderLoadFailed
            } else {
                loadError = AppText.Chat.loadFailed
            }
            return false
        }
    }

    // Reuse the opened conversation; only contact entry without one needs the POST.
    private func getOrCreateConversation() async throws -> ConversationResponseDTO {
        if let conversation { return conversation }
        guard let contactID else { throw APIError.invalidResponse }
        let openedConversation = try await requestExecutor.executeAuthenticatedRequest {
            idToken in
            try await service.getOrCreateDirectConversation(
                contactID: contactID,
                idToken: idToken
            )
        }
        try Task.checkCancellation()
        conversation = openedConversation
        return openedConversation
    }

    private func fetchValidatedHistoryPage(
        conversationID: String,
        cursor: String?,
        pageSize: Int
    ) async throws -> MessagePageResponseDTO {
        let page = try await requestExecutor.executeAuthenticatedRequest { idToken in
            try await service.fetchMessageHistoryPage(
                conversationID: conversationID,
                cursor: cursor,
                idToken: idToken,
                pageSize: pageSize
            )
        }

        guard page.items.allSatisfy({ $0.conversationId == conversationID }) else {
            throw APIError.invalidResponse
        }

        if page.hasMore {
            guard !page.items.isEmpty, let next = page.nextCursor,
                  next != cursor else { throw APIError.invalidResponse }
        }
        return page
    }

    private func uniqueMessagesInReadingOrder(
        _ newestFirst: [MessageResponseDTO]
    ) -> [MessageResponseDTO] {
        var seenIDs: Set<String> = []
        return newestFirst.reversed().filter { seenIDs.insert($0.id).inserted }
    }
}
