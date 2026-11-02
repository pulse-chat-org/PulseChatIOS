nonisolated enum InfiniteListMode: Equatable {
    case standard
    case reverse

    var paginationEdge: PaginationEdge {
        self == .standard ? .end : .start
    }

    var initialEdge: PaginationEdge {
        self == .standard ? .start : .end
    }
}
