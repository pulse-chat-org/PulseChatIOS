nonisolated enum InfiniteListRenderID<ID: Hashable & Sendable>: Hashable, Sendable {
    case item(ID)
    case placeholder(Int)
}

nonisolated enum InfiniteListSection: Hashable, Sendable {
    case content
}
