import Observation

@MainActor
@Observable
final class AppSession {
    private(set) var state: SessionState = .restoring
    let tokenStore: TokenStore
    private let service: SessionService
    private var isRestoring = false
    private(set) var isSigningOut = false
    private(set) var signOutError: String?
    private var restoreTask: Task<AuthUserDTO?, Error>?
    let authenticatedRequestExecutor: AuthenticatedRequestExecutor
    
    init(tokenStore: TokenStore? = nil) {
        let resolvedStore = tokenStore ?? TokenStore(
            service: AppConfiguration.keychainService
        )
        let auth = AuthService()
        let refresher = TokenRefresher(tokenStore: resolvedStore, auth: auth)
        let executor = AuthenticatedRequestExecutor(
            tokenStore: resolvedStore,
            refresher: refresher
        )

        self.tokenStore = resolvedStore
        self.authenticatedRequestExecutor = executor
        self.service = SessionService(auth: auth, requestExecutor: executor)
    }

    func restore() async {
        guard !isRestoring else { return }
        switch state {
        case .signedIn, .signedOut: return
        case .restoring, .failed: break
        }
        isRestoring = true
        state = .restoring
        let operation = Task {
            try await service.restore()
        }
        restoreTask = operation

        defer {
            restoreTask = nil
            isRestoring = false
        }
        do {
            let user = try await withTaskCancellationHandler {
                try await operation.value
            } onCancel: {
                operation.cancel()
            }
            guard !operation.isCancelled else { return }
            
            try Task.checkCancellation()
            if let user {
                state = .signedIn(user)
            } else {
                state = .signedOut
            }
        } catch {
            guard !Task.isCancelled, !operation.isCancelled else {
                return
            }
            if case APIError.http(let code) = error,
               code == HTTPStatusCode.unauthorized {
                state = .signedOut
            } else {
                state = .failed
            }
        }
    }

    func completeLogin(user: AuthUserDTO) {
        restoreTask?.cancel()
        state = .signedIn(user)
    }
    
    func signOut() async {
        guard case .signedIn = state, !isSigningOut else { return }
        restoreTask?.cancel()
        isSigningOut = true
        signOutError = nil
        defer { isSigningOut = false }

        do {
            try await tokenStore.delete()
            state = .signedOut
        } catch {
            signOutError = AppText.Session.signOutFailed
        }
    }
}
