import Observation
import Foundation

@MainActor
@Observable
final class ContactsViewModel {
    private(set) var page: CursorPageResponseDTO<ContactResponseDTO>?
    private(set) var isLoading = false
    private(set) var loadError: String?
    private var activeLoadID: UUID?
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
        let loadID = UUID()
        activeLoadID = loadID
        isLoading = true
        loadError = nil
        defer {
            if activeLoadID == loadID {
                activeLoadID = nil
                isLoading = false
            }
        }

        do {
            let loadedPage = try await requestExecutor.executeAuthenticatedRequest { idToken in
                try await service.fetchFirstContactsPage(idToken: idToken)
            }
            try Task.checkCancellation()
            guard activeLoadID == loadID else { return }
            page = loadedPage
        } catch AuthError.sessionChanged {
            return
        } catch {
            guard !Task.isCancelled, activeLoadID == loadID else { return }
            loadError = AppText.Contacts.loadFailed
        }
    }

}
