import Foundation

nonisolated struct AuthTokens: Codable, Sendable {
    let idToken: String
    let refreshToken: String
    let expiresAt: Date
    
    var isExpired: Bool {
        Date() >= expiresAt
    }

    static func make(
        idToken: String,
        refreshToken: String,
        expiresIn: String,
        requestedAt: Date
    ) throws -> AuthTokens {
        guard
            let lifetime = TimeInterval(expiresIn),
            lifetime.isFinite,
            lifetime > .zero,
            !idToken.isEmpty,
            !refreshToken.isEmpty
        else {
            throw AuthError.invalidTokenResponse
        }

        let expiresAt = requestedAt.addingTimeInterval(lifetime)
        guard expiresAt.timeIntervalSince1970.isFinite else {
            throw AuthError.invalidTokenResponse
        }

        return AuthTokens(
            idToken: idToken,
            refreshToken: refreshToken,
            expiresAt: expiresAt
        )
    }
}
