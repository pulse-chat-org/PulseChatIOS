import CoreGraphics

nonisolated struct InfiniteListViewportAnchor<ID: Hashable & Sendable> {
    let itemID: ID
    let distanceFromViewportTop: CGFloat
}
