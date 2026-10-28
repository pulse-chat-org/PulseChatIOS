import Observation
import Foundation

@MainActor
@Observable
final class LoginViewModel {
    private(set) var isSubmitting = false
    private(set) var errorMessage: String?
    private let service: AuthService
    private let tokenStore: TokenStore
    private(set) var user: AuthUserDTO?
    
    init(service: AuthService? = nil, tokenStore: TokenStore) {
        self.service = service ?? AuthService()
        self.tokenStore = tokenStore
    }

    func login(username: String, password: String) async {
        guard !isSubmitting else { return }
        isSubmitting = true
        errorMessage = nil
        user = nil
        defer { isSubmitting = false }

        do {
            let loginStartedAt = Date()
            let result = try await service.login(
                username: username,
                password: password
            )
            try Task.checkCancellation()
            
            let tokens = try AuthTokens.make(
                idToken: result.idToken,
                refreshToken: result.refreshToken,
                expiresIn: result.expiresIn,
                requestedAt: loginStartedAt
            )
            let currentUser = try await service.currentUser(idToken: tokens.idToken)
            try Task.checkCancellation()
            try await tokenStore.replaceSession(tokens)
            try Task.checkCancellation()
            user = currentUser
        } catch {
            guard !Task.isCancelled else { return }
            if case APIError.http(let statusCode) = error,
               statusCode == HTTPStatusCode.unauthorized {
                errorMessage = AppText.Login.invalidCredentials
            } else {
                errorMessage = AppText.Login.requestFailed
            }
        }
    }
}
