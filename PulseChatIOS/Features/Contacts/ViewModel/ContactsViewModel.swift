import Observation

@MainActor
@Observable
final class ContactsViewModel {
    private(set) var page: CursorPageResponseDTO<ContactResponseDTO>?
    private(set) var isLoading = false
    private(set) var loadError: String?

    private let service: ContactsService
    private let requestExecutor: AuthenticatedRequestExecutor

    init(
        requestExecutor: AuthenticatedRequestExecutor,
        service: ContactsService? = nil
    ) {
        self.requestExecutor = requestExecutor
        self.service = service ?? ContactsService()
    }

    func loadFirstContactsPage() async {
        guard !isLoading else { return }
        isLoading = true
        loadError = nil
        defer { isLoading = false }

        do {
            let loadedPage = try await requestExecutor.executeAuthenticatedRequest {
                idToken in
                try await service.fetchFirstContactsPage(idToken: idToken)
            }
            try Task.checkCancellation()
            page = loadedPage
        } catch AuthError.sessionChanged {
            return
        } catch {
            guard !Task.isCancelled else { return }
            loadError = AppText.Contacts.loadFailed
        }
    }
}
