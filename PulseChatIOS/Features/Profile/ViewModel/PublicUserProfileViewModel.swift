import Observation

@MainActor
@Observable
final class PublicUserProfileViewModel {
    private(set) var profile: PublicUserProfileResponseDTO?
    private(set) var relationship: ContactRelationshipResponseDTO?
    private(set) var isLoading = false
    private(set) var isDeletingContact = false
    private(set) var loadError: String?
    private(set) var relationshipError: String?
    private(set) var deleteError: String?

    private let userID: String
    private let service: ProfileService
    private let contactsService: ContactsService
    private let requestExecutor: AuthenticatedRequestExecutor

    init(
        userID: String,
        requestExecutor: AuthenticatedRequestExecutor,
        service: ProfileService? = nil,
        contactsService: ContactsService? = nil
    ) {
        self.userID = userID
        self.requestExecutor = requestExecutor
        self.service = service ?? ProfileService()
        self.contactsService = contactsService ?? ContactsService()
    }

    func loadPublicProfile() async {
        guard !isLoading, !isDeletingContact else { return }
        isLoading = true
        loadError = nil
        relationshipError = nil
        deleteError = nil
        relationship = nil
        defer { isLoading = false }

        do {
            let loadedProfile = try await requestExecutor.executeAuthenticatedRequest {
                idToken in
                try await service.fetchPublicProfile(
                    userID: userID,
                    idToken: idToken
                )
            }
            try Task.checkCancellation()
            profile = loadedProfile
            await loadContactRelationship()
        } catch AuthError.sessionChanged {
            return
        } catch {
            guard !Task.isCancelled else { return }
            loadError = AppText.PublicProfile.loadFailed
        }
    }

    private func loadContactRelationship() async {
        do {
            let loadedRelationship = try await requestExecutor.executeAuthenticatedRequest {
                idToken in
                try await contactsService.fetchContactRelationship(
                    userID: userID,
                    idToken: idToken
                )
            }
            try Task.checkCancellation()
            relationship = loadedRelationship
        } catch AuthError.sessionChanged {
            return
        } catch {
            guard !Task.isCancelled else { return }
            relationshipError = AppText.PublicProfile.relationshipLoadFailed
        }
    }

    func deleteCurrentContact() async -> Bool {
        guard !isLoading, !isDeletingContact,
              let contact = relationship?.contact else { return false }
        isDeletingContact = true
        deleteError = nil
        defer { isDeletingContact = false }

        do {
            try await requestExecutor.executeAuthenticatedRequest { idToken in
                try await contactsService.deleteContact(
                    contactID: contact.id,
                    idToken: idToken
                )
            }
            try Task.checkCancellation()
            relationship = ContactRelationshipResponseDTO(contact: nil)
            return true
        } catch AuthError.sessionChanged {
            return false
        } catch {
            guard !Task.isCancelled else { return false }
            relationship = nil
            deleteError = AppText.PublicProfile.removeContactFailed
            return false
        }
    }
}
