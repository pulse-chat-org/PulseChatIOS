nonisolated enum InfiniteListScrollTarget<ID: Hashable & Sendable>: Equatable, Sendable {
    case start
    case end
    case item(ID)
}

nonisolated struct InfiniteListScrollRequest<ID: Hashable & Sendable>: Equatable, Sendable {
    let sequence: Int
    let target: InfiniteListScrollTarget<ID>
}
