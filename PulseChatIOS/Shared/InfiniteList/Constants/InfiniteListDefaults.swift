import CoreGraphics

nonisolated enum InfiniteListDefaults {
    static let pageSize = PaginationConstants.pageSize
    static let loadingPlaceholderCount = 0
    static let boundaryVisiblePercent: CGFloat = 50
    static let fullPercent: CGFloat = 100
    static let initialContentRevision = 0
}
