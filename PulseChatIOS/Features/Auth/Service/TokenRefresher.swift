import Foundation

@MainActor
final class TokenRefresher {
    private let auth: AuthService
    private let tokenStore: TokenStore
    private var inFlight: Task<AuthTokens, Error>?
    private var inFlightGeneration: UUID?

    init(tokenStore: TokenStore, auth: AuthService? = nil) {
        self.tokenStore = tokenStore
        self.auth = auth ?? AuthService()
    }

    func refresh(
        _ tokens: AuthTokens,
        generation expectedGeneration: UUID
    ) async throws -> AuthTokens {
        if let inFlight {
            if inFlightGeneration == expectedGeneration {
                return try await inFlight.value
            }
            inFlight.cancel()
        }
        let operation = Task { [auth, tokenStore] in
            let requestedAt = Date()
            let result = try await auth.refresh(
                refreshToken: tokens.refreshToken
            )
            try Task.checkCancellation()
            let renewed = try AuthTokens.make(
                idToken: result.idToken,
                refreshToken: result.refreshToken,
                expiresIn: result.expiresIn,
                requestedAt: requestedAt
            )
            try await tokenStore.updateTokens(
                renewed,
                matching: expectedGeneration
            )
            return renewed
        }
        inFlight = operation
        inFlightGeneration = expectedGeneration
        defer {
            if inFlightGeneration == expectedGeneration {
                inFlight = nil
                inFlightGeneration = nil
            }
        }
        return try await operation.value
    }
}
