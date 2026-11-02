import Observation
import Foundation

@MainActor
@Observable
final class ContactsViewModel {
    private(set) var query = ""
    private(set) var displayedContacts: [ContactResponseDTO] = []
    private(set) var hasLoadedCurrentQuery = false
    private(set) var isLoading = false
    private(set) var isLoadingNextPage = false
    private(set) var loadError: String?
    private(set) var pageLoadError: String?

    private var pageSize = PaginationConstants.pageSize
    private var nextRequest: ContactsPageRequest?
    private var activeLoadID: UUID?
    private var activePageLoadID: UUID?
    private var datasetRevision = UUID()
    private let service: ContactsService
    private let requestExecutor: AuthenticatedRequestExecutor

    init(
        requestExecutor: AuthenticatedRequestExecutor,
        service: ContactsService? = nil
    ) {
        self.requestExecutor = requestExecutor
        self.service = service ?? ContactsService()
    }

    var hasMoreContacts: Bool { nextRequest != nil }

    var emptyMessage: String {
        query.isEmpty ? AppText.Contacts.emptyMessage : AppText.Contacts.searchEmptyMessage
    }

    func loadContacts(
        matching text: String,
        waitsForTyping: Bool = false,
        pageSize: Int = PaginationConstants.pageSize
    ) async {
        guard !Task.isCancelled else { return }
        let requestedQuery = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let loadID = UUID()
        activeLoadID = loadID
        datasetRevision = UUID()
        activePageLoadID = nil
        isLoadingNextPage = false
        pageLoadError = nil
        if query != requestedQuery || self.pageSize != pageSize {
            displayedContacts = []
            nextRequest = nil
            hasLoadedCurrentQuery = false
        }
        self.pageSize = pageSize
        query = requestedQuery
        isLoading = true
        loadError = nil
        defer {
            if activeLoadID == loadID {
                activeLoadID = nil
                isLoading = false
            }
        }
        do {
            if waitsForTyping && !requestedQuery.isEmpty {
                try await Task.sleep(nanoseconds: ContactSearchConstants.debounceNanoseconds)
            }
            try Task.checkCancellation()
            let request: ContactsPageRequest = requestedQuery.isEmpty
                ? .contacts(cursor: nil, newer: false)
                : .search(query: requestedQuery, page: PaginationConstants.firstSearchPage)
            let loadedPage = try await fetchPage(request, pageSize: pageSize)
            try Task.checkCancellation()
            guard activeLoadID == loadID else { return }
            displayedContacts = mergeContacts(loadedPage.items, into: [])
            nextRequest = loadedPage.nextRequest
            hasLoadedCurrentQuery = true
        } catch AuthError.sessionChanged {
            return
        } catch {
            guard !Task.isCancelled, activeLoadID == loadID else { return }
            loadError = AppText.Contacts.loadFailed
        }
    }

    func loadNextContactsPage(
        pageSize: Int = PaginationConstants.pageSize
    ) async {
        guard !Task.isCancelled, !isLoading, !isLoadingNextPage,
              loadError == nil, hasLoadedCurrentQuery, self.pageSize == pageSize,
              let request = nextRequest else { return }
        let loadID = UUID()
        let expectedRevision = datasetRevision
        activePageLoadID = loadID
        isLoadingNextPage = true
        pageLoadError = nil
        defer {
            if activePageLoadID == loadID {
                activePageLoadID = nil
                isLoadingNextPage = false
            }
        }
        do {
            let loadedPage = try await fetchPage(request, pageSize: pageSize)
            try Task.checkCancellation()
            guard datasetRevision == expectedRevision,
                  activePageLoadID == loadID else { return }
            displayedContacts = mergeContacts(loadedPage.items, into: displayedContacts)
            nextRequest = loadedPage.nextRequest
        } catch AuthError.sessionChanged {
            return
        } catch {
            guard !Task.isCancelled, datasetRevision == expectedRevision,
                  activePageLoadID == loadID else { return }
            pageLoadError = AppText.Contacts.pageLoadFailed
        }
    }

    private func mergeContacts(
        _ incoming: [ContactResponseDTO],
        into existing: [ContactResponseDTO]
    ) -> [ContactResponseDTO] {
        var merged = existing
        var positions: [String: Int] = [:]
        for (index, contact) in merged.enumerated() { positions[contact.id] = index }
        for contact in incoming {
            if let index = positions[contact.id] {
                merged[index] = contact
            } else {
                positions[contact.id] = merged.count
                merged.append(contact)
            }
        }
        return merged
    }

    private func fetchPage(
        _ request: ContactsPageRequest,
        pageSize: Int
    ) async throws -> ContactsPageModel {
        switch request {
        case .contacts(let cursor, let newer):
            let response = try await requestExecutor.executeAuthenticatedRequest { idToken in
                try await service.fetchContactsPage(
                    cursor: cursor, idToken: idToken, newer: newer, pageSize: pageSize
                )
            }
            if response.hasMore {
                guard let nextCursor = response.nextCursor, nextCursor != cursor else {
                    throw APIError.invalidResponse
                }
            }
            return ContactsPageModel(
                items: response.items,
                nextRequest: response.hasMore
                    ? response.nextCursor.map { .contacts(cursor: $0, newer: false) } : nil
            )
        case .search(let query, let page):
            let response = try await requestExecutor.executeAuthenticatedRequest { idToken in
                try await service.searchContacts(
                    query: query, page: page, idToken: idToken, pageSize: pageSize
                )
            }
            if response.hasMore {
                guard let nextPage = response.nextPage, nextPage > page else {
                    throw APIError.invalidResponse
                }
            }
            return ContactsPageModel(
                items: response.items,
                nextRequest: response.hasMore
                    ? response.nextPage.map { .search(query: query, page: $0) } : nil
            )
        }
    }
}
