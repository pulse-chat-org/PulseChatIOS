import Observation

@MainActor
@Observable
final class ContactRecommendationsViewModel {
    private(set) var recommendations: [ContactRecommendationResponseDTO] = []
    private(set) var isLoading = false
    private(set) var loadError: String?
    private(set) var hasLoaded = false
    private(set) var addingUserID: String?
    private(set) var addError: String?

    private let service: ContactsService
    private let requestExecutor: AuthenticatedRequestExecutor

    init(
        requestExecutor: AuthenticatedRequestExecutor,
        service: ContactsService? = nil
    ) {
        self.requestExecutor = requestExecutor
        self.service = service ?? ContactsService()
    }

    func loadRecommendations() async {
        guard !isLoading, addingUserID == nil else { return }
        isLoading = true
        loadError = nil
        defer { isLoading = false }

        do {
            let loaded = try await requestExecutor.executeAuthenticatedRequest {
                idToken in
                try await service.fetchContactRecommendations(idToken: idToken)
            }
            try Task.checkCancellation()
            recommendations = loaded
            hasLoaded = true
        } catch AuthError.sessionChanged {
            return
        } catch {
            guard !Task.isCancelled else { return }
            loadError = AppText.Contacts.recommendationsLoadFailed
        }
    }
    
    func addContact(userID: String) async -> Bool {
        guard !isLoading, addingUserID == nil else { return false }
        addingUserID = userID
        addError = nil
        defer { addingUserID = nil }

        do {
            let confirmedContacts = try await requestExecutor.executeAuthenticatedRequest {
                idToken in
                try await service.createContact(
                    userID: userID,
                    idToken: idToken
                )
            }
            try Task.checkCancellation()

            guard confirmedContacts.contains(where: {
                $0.contactUserId == userID
            }) else {
                addError = AppText.Contacts.addFailed
                return false
            }

            recommendations.removeAll { $0.userId == userID }
            return true
        } catch AuthError.sessionChanged {
            return false
        } catch {
            guard !Task.isCancelled else { return false }
            addError = AppText.Contacts.addFailed
            return false
        }
    }
}
