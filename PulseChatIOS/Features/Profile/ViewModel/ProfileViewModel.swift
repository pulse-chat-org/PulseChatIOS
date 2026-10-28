import Observation
import Foundation

@MainActor
@Observable
final class ProfileViewModel {
    private(set) var profile: ProfileResponseDTO?
    private(set) var isLoading = false
    private(set) var loadError: String?
    private let service: ProfileService
    private let requestExecutor: AuthenticatedRequestExecutor
    private(set) var isSaving = false
    private(set) var saveError: String?
    private(set) var isUploadingAvatar = false
    private(set) var avatarUploadError: String?
    private let avatarImageProcessor = AvatarImageProcessor()

    init(
        requestExecutor: AuthenticatedRequestExecutor,
        service: ProfileService? = nil
    ) {
        self.requestExecutor = requestExecutor
        self.service = service ?? ProfileService()
    }

    func loadCurrentProfile() async {
        guard !isLoading, !isSaving, !isUploadingAvatar else { return }
        isLoading = true
        loadError = nil
        defer { isLoading = false }

        do {
            let loadedProfile = try await requestExecutor.executeAuthenticatedRequest { idToken in
                try await service.fetchCurrentProfile(idToken: idToken)
            }
            try Task.checkCancellation()
            profile = loadedProfile
        } catch AuthError.sessionChanged {
            return
        } catch {
            guard !Task.isCancelled else { return }
            loadError = AppText.Profile.loadFailed
        }
    }
    
    func saveCurrentProfile(request: ProfileUpdateRequestDTO) async -> Bool {
        guard !isSaving, !isLoading, !isUploadingAvatar else { return false }
        isSaving = true
        saveError = nil
        defer { isSaving = false }

        do {
            let updatedProfile = try await requestExecutor.executeAuthenticatedRequest { idToken in
                try await service.updateCurrentProfile(
                    request: request,
                    idToken: idToken
                )
            }
            try Task.checkCancellation()
            profile = updatedProfile
            return true
        } catch AuthError.sessionChanged {
            return false
        } catch {
            guard !Task.isCancelled else { return false }
            saveError = AppText.Profile.saveFailed
            return false
        }
    }
    
    func uploadCurrentAvatar(from file: PickedAvatarFile) async {
        defer {
            try? FileManager.default.removeItem(at: file.fileURL)
        }
        guard !isLoading, !isSaving, !isUploadingAvatar else { return }

        isUploadingAvatar = true
        avatarUploadError = nil
        defer { isUploadingAvatar = false }

        do {
            let jpegData = try await avatarImageProcessor.prepareJPEGData(
                fileURL: file.fileURL
            )
            try Task.checkCancellation()

            let updatedProfile = try await requestExecutor.executeAuthenticatedRequest {
                idToken in
                try await service.uploadCurrentAvatar(
                    jpegData: jpegData,
                    idToken: idToken
                )
            }

            try Task.checkCancellation()
            profile = updatedProfile
        } catch AuthError.sessionChanged {
            return
        } catch {
            guard !Task.isCancelled else { return }
            avatarUploadError = AppText.Profile.avatarUploadFailed
        }
    }
}
