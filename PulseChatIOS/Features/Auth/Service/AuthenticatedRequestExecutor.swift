@MainActor
final class AuthenticatedRequestExecutor {
    private let tokenStore: TokenStore
    private let refresher: TokenRefresher

    init(tokenStore: TokenStore, refresher: TokenRefresher) {
        self.tokenStore = tokenStore
        self.refresher = refresher
    }

    func executeAuthenticatedRequest<Response>(
        _ request: @MainActor (String) async throws -> Response
    ) async throws -> Response {
        try Task.checkCancellation()
        let snapshot = try await tokenStore.readSnapshot()
        guard var tokens = snapshot.tokens else { throw AuthError.missingSession }
        let refreshedBeforeRequest = tokens.isExpired
        if refreshedBeforeRequest {
            tokens = try await refresher.refresh(tokens, generation: snapshot.generation)
        }
        try Task.checkCancellation()
        let response: Response
        do {
            response = try await request(tokens.idToken)
        } catch APIError.http(let code)
            where code == HTTPStatusCode.unauthorized && !refreshedBeforeRequest {
            try Task.checkCancellation()
            tokens = try await refresher.refresh(tokens, generation: snapshot.generation)
            try Task.checkCancellation()
            response = try await request(tokens.idToken)
        }
        try await tokenStore.validateSessionGeneration(snapshot.generation)
        try Task.checkCancellation()
        return response
    }
}
