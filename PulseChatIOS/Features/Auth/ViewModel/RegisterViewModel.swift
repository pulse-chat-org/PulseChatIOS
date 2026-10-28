import Observation

@MainActor
@Observable
final class RegisterViewModel {
    private(set) var isRegistering = false
    private(set) var errorMessage: String?
    private let service: AuthService

    init(service: AuthService? = nil) {
        self.service = service ?? AuthService()
    }

    func registerAccount(request: RegisterRequestDTO) async -> Bool {
        guard !isRegistering else { return false }
        isRegistering = true
        errorMessage = nil
        defer { isRegistering = false }

        do {
            try Task.checkCancellation()
            _ = try await service.registerAccount(request: request)
            try Task.checkCancellation()
            return true
        } catch {
            guard !Task.isCancelled else { return false }
            switch error {
            case APIError.http(let code) where code == HTTPStatusCode.conflict:
                errorMessage = AppText.Register.accountExists
            case APIError.http(let code) where code == HTTPStatusCode.forbidden:
                errorMessage = AppText.Register.registrationUnavailable
            default:
                errorMessage = AppText.Register.requestFailed
            }
            return false
        }
    }
}
