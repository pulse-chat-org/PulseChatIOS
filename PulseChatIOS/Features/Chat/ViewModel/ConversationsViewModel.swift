
import Observation

@MainActor
@Observable
final class ConversationsViewModel {
    private(set) var conversations: [ConversationResponseDTO] = []
    private(set) var nextCursor: String?
    private(set) var hasLoaded = false
    private(set) var isLoading = false
    private(set) var loadError: String?
    private(set) var pageError: String?

    private let requestExecutor: AuthenticatedRequestExecutor
    private let service: ConversationService

    init(requestExecutor: AuthenticatedRequestExecutor) {
        self.requestExecutor = requestExecutor
        self.service = ConversationService()
    }

    // Load the inbox or append the next page when the reader reaches the bottom.
    func loadPage(cursor: String?, pageSize: Int) async {
        guard !Task.isCancelled, !isLoading else { return }

        if let cursor {
            guard cursor == nextCursor else { return }
            pageError = nil
        } else {
            guard !hasLoaded else { return }
            loadError = nil
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let page = try await requestExecutor.executeAuthenticatedRequest { idToken in
                try await service.fetchConversationsPage(
                    cursor: cursor,
                    idToken: idToken,
                    pageSize: pageSize
                )
            }
            try Task.checkCancellation()

            if page.hasMore {
                guard !page.items.isEmpty, let next = page.nextCursor,
                      next != cursor else { throw APIError.invalidResponse }
            }

            var seenIDs = Set(conversations.map(\.id))
            conversations.append(contentsOf: page.items.filter {
                seenIDs.insert($0.id).inserted
            })
            nextCursor = page.hasMore ? page.nextCursor : nil
            hasLoaded = true
        } catch AuthError.sessionChanged {
            return
        } catch {
            guard !Task.isCancelled else { return }
            if cursor == nil {
                loadError = AppText.Conversations.loadFailed
            } else {
                pageError = AppText.Conversations.pageLoadFailed
            }
        }
    }
}
