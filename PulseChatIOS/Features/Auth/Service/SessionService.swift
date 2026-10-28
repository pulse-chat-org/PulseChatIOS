@MainActor
struct SessionService {
    private let auth: AuthService
    private let requestExecutor: AuthenticatedRequestExecutor

    init(
        auth: AuthService,
        requestExecutor: AuthenticatedRequestExecutor
    ) {
        self.auth = auth
        self.requestExecutor = requestExecutor
    }

    func restore() async throws -> AuthUserDTO? {
        do {
            return try await requestExecutor.executeAuthenticatedRequest { idToken in
                try await auth.currentUser(idToken: idToken)
            }
        } catch AuthError.missingSession {
            return nil
        }
    }
}
