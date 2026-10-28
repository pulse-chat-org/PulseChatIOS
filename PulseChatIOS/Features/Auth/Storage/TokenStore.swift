import Foundation

actor TokenStore {
    private let keychain: KeychainStore
    private var generation = UUID()

    init(service: String) {
        keychain = KeychainStore(service: service)
    }

    private func write(_ tokens: AuthTokens) throws {
        let data = try JSONEncoder().encode(tokens)
        try keychain.save(data, account: AuthStorage.tokenAccount)
    }
    
    func replaceSession(_ tokens: AuthTokens) throws {
        try write(tokens)
        generation = UUID()
    }

    func updateTokens(
        _ tokens: AuthTokens,
        matching expectedGeneration: UUID
    ) throws {
        guard generation == expectedGeneration else {
            throw AuthError.sessionChanged
        }
        try write(tokens)
    }

    private func read() throws -> AuthTokens? {
        guard let data = try keychain.read(
            account: AuthStorage.tokenAccount
        ) else { return nil }
        return try JSONDecoder().decode(AuthTokens.self, from: data)
    }

    func delete() throws {
        try keychain.delete(account: AuthStorage.tokenAccount)
        generation = UUID()
    }
    
    func readSnapshot() throws -> TokenSnapshot {
        TokenSnapshot(generation: generation, tokens: try read())
    }
    
    func validateSessionGeneration(_ expectedGeneration: UUID) throws {
        guard generation == expectedGeneration else {
            throw AuthError.sessionChanged
        }
    }
}
