import UIKit

struct InfiniteListPresentation<Item: Identifiable & Equatable>: Equatable
where Item.ID: Sendable {
    let items: [Item]
    let mode: InfiniteListMode
    let placeholderCount: Int
    let contentInsets: NSDirectionalEdgeInsets
    let itemSpacing: CGFloat
    let boundaryVisiblePercent: CGFloat
    let contentRevision: Int

    var renderedIDs: [InfiniteListRenderID<Item.ID>] {
        let dataIDs = items.map { InfiniteListRenderID<Item.ID>.item($0.id) }
        let placeholders = (0..<placeholderCount).map {
            InfiniteListRenderID<Item.ID>.placeholder($0)
        }
        return mode == .reverse
            ? placeholders + dataIDs
            : dataIDs + placeholders
    }
}
