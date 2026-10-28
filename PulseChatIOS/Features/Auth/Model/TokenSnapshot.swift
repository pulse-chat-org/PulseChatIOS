import Foundation

nonisolated struct TokenSnapshot: Sendable {
    let generation: UUID
    let tokens: AuthTokens?
}
