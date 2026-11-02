import SwiftUI

@MainActor
struct InfiniteListCollectionView<
    Item: Identifiable & Equatable,
    Row: View,
    Skeleton: View,
    Separator: View
>: UIViewControllerRepresentable where Item.ID: Sendable {
    let presentation: InfiniteListPresentation<Item>
    let scrollRequest: InfiniteListScrollRequest<Item.ID>?
    let canRequestNextPage: Bool
    let waitForInteraction: Bool
    let isRefreshing: Bool
    let onBoundaryReached: () -> Bool
    let onVisibleItemsChanged: ((Set<Item.ID>) -> Void)?
    let onRefresh: (() -> Void)?
    let itemContent: (Item) -> Row
    let skeletonContent: (Int) -> Skeleton
    let separatorContent: () -> Separator

    func makeUIViewController(
        context: Context
    ) -> InfiniteListCollectionController<Item, Row, Skeleton, Separator> {
        InfiniteListCollectionController()
    }

    func updateUIViewController(
        _ controller: InfiniteListCollectionController<Item, Row, Skeleton, Separator>,
        context: Context
    ) {
        controller.itemContent = itemContent
        controller.skeletonContent = skeletonContent
        controller.separatorContent = separatorContent
        controller.onBoundaryReached = onBoundaryReached
        controller.onVisibleItemsChanged = onVisibleItemsChanged
        controller.onRefresh = onRefresh
        controller.canRequestNextPage = canRequestNextPage
        controller.waitForInteraction = waitForInteraction
        controller.updateRefreshControl(
            enabled: onRefresh != nil,
            isRefreshing: isRefreshing
        )
        controller.updatePresentation(presentation, scrollRequest: scrollRequest)
    }

    static func dismantleUIViewController(
        _ controller: InfiniteListCollectionController<Item, Row, Skeleton, Separator>,
        coordinator: ()
    ) {
        controller.stopRendering()
    }
}
