import UIKit
import SwiftUI

@MainActor
final class InfiniteListCollectionController<
    Item: Identifiable & Equatable,
    Row: View,
    Skeleton: View,
    Separator: View
>: UICollectionViewController where Item.ID: Sendable {
    typealias RenderID = InfiniteListRenderID<Item.ID>

    var itemContent: ((Item) -> Row)?
    var skeletonContent: ((Int) -> Skeleton)?
    var separatorContent: (() -> Separator)?
    var onBoundaryReached: (() -> Bool)?
    var onVisibleItemsChanged: ((Set<Item.ID>) -> Void)?
    var onRefresh: (() -> Void)?
    var canRequestNextPage = false
    var waitForInteraction = true

    private var itemsByID: [Item.ID: Item] = [:]
    private var renderedPresentation: InfiniteListPresentation<Item>?
    private var pendingPresentation: InfiniteListPresentation<Item>?
    private var renderingTask: Task<Void, Never>?
    private var visibilityTask: Task<Void, Never>?
    private var isRefreshingContent = false
    private var receivedScrollRequest: InfiniteListScrollRequest<Item.ID>?
    private var pendingScrollTarget: InfiniteListScrollTarget<Item.ID>?
    private var hasUserInteracted = false
    private var lastRequestedBoundary: Item.ID?
    private var lastPublishedVisibleIDs: Set<Item.ID>?
    private var hasInitializedPosition = false
    private var renderedIDs: [RenderID] = []

    init() {
        super.init(collectionViewLayout: InfiniteListCollectionLayout())
    }

    private var listLayout: InfiniteListCollectionLayout {
        collectionView.collectionViewLayout as! InfiniteListCollectionLayout
    }

    private lazy var dataSource: UICollectionViewDiffableDataSource<
        InfiniteListSection, RenderID
    > = {
        let registration = cellRegistration

        return UICollectionViewDiffableDataSource<
            InfiniteListSection, RenderID
        >(collectionView: collectionView) { collectionView, indexPath, id in
            collectionView.dequeueConfiguredReusableCell(
                using: registration,
                for: indexPath,
                item: id
            )
        }
    }()

    private lazy var cellRegistration = UICollectionView.CellRegistration<
        UICollectionViewCell, RenderID
    > { [weak self] cell, _, id in
        guard let self, let separatorContent = self.separatorContent else { return }
        let showsSeparator = self.renderedIDs.last != id
        switch id {
        case .item(let itemID):
            guard let item = self.itemsByID[itemID],
                  let itemContent = self.itemContent else { return }
            cell.contentConfiguration = UIHostingConfiguration {
                VStack(spacing: .zero) {
                    itemContent(item)
                    if showsSeparator { separatorContent() }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .margins(.all, 0)
        case .placeholder(let index):
            guard let skeletonContent = self.skeletonContent else { return }
            cell.contentConfiguration = UIHostingConfiguration {
                VStack(spacing: .zero) {
                    skeletonContent(index)
                    if showsSeparator { separatorContent() }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .margins(.all, 0)
        }
        cell.backgroundConfiguration = UIBackgroundConfiguration.clear()
    }

    required init?(coder: NSCoder) { return nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        collectionView.backgroundColor = .clear
        collectionView.alwaysBounceVertical = true
        collectionView.allowsSelection = false
        _ = dataSource
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard renderingTask == nil else { return }
        applyPendingScroll()
        publishVisibleItems()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard renderingTask == nil else { return }
        applyPendingScroll()
        scheduleVisibleItemsUpdate()
    }

    // Keep refresh ownership in InfiniteList, not in this UIKit renderer.
    func updateRefreshControl(enabled: Bool, isRefreshing: Bool) {
        loadViewIfNeeded()
        if enabled, collectionView.refreshControl == nil {
            let control = UIRefreshControl()
            control.addAction(UIAction { [weak self] _ in
                guard let self else { return }
                // A refresh starts a new paging cycle, even if its first item is unchanged.
                lastRequestedBoundary = nil
                isRefreshingContent = true
                onRefresh?()
            }, for: .valueChanged)
            collectionView.refreshControl = control
        } else if !enabled {
            collectionView.refreshControl = nil
        }
        if isRefreshing, !isRefreshingContent {
            lastRequestedBoundary = nil
        }
        isRefreshingContent = isRefreshing
        if isRefreshing {
            collectionView.refreshControl?.beginRefreshing()
        } else {
            collectionView.refreshControl?.endRefreshing()
        }
        scheduleVisibleItemsUpdate()
    }

    // Serialize data and skeleton changes through the same anchor-preserving path.
    func updatePresentation(
        _ incoming: InfiniteListPresentation<Item>,
        scrollRequest: InfiniteListScrollRequest<Item.ID>?
    ) {
        loadViewIfNeeded()
        if !hasInitializedPosition {
            hasInitializedPosition = true
            pendingScrollTarget = incoming.mode == .reverse ? .end : .start
            listLayout.pinnedEdge = incoming.mode.initialEdge
        }
        if let scrollRequest, scrollRequest != receivedScrollRequest {
            receivedScrollRequest = scrollRequest
            pendingScrollTarget = scrollRequest.target
            switch scrollRequest.target {
            case .start: listLayout.pinnedEdge = .start
            case .end: listLayout.pinnedEdge = .end
            case .item: listLayout.pinnedEdge = nil
            }
        }
        pendingPresentation = incoming
        guard renderingTask == nil else { return }
        renderingTask = Task { [weak self] in
            guard let self else { return }
            defer {
                renderingTask = nil
                if !Task.isCancelled { scheduleVisibleItemsUpdate() }
            }
            while !Task.isCancelled, let incoming = pendingPresentation {
                pendingPresentation = nil
                guard incoming != renderedPresentation else {
                    applyPendingScroll()
                    continue
                }
                let anchor = pendingScrollTarget == nil ? captureViewportAnchor() : nil
                let nextByID = Dictionary(
                    uniqueKeysWithValues: incoming.items.map { ($0.id, $0) }
                )
                let nextIDs = incoming.renderedIDs
                let currentIDs = Set(dataSource.snapshot().itemIdentifiers)
                let revisionChanged =
                    incoming.contentRevision != renderedPresentation?.contentRevision
                let previousLast = renderedIDs.last
                let changedIDs = nextIDs.filter { id in
                    guard currentIDs.contains(id) else { return false }
                    if revisionChanged || id == previousLast || id == nextIDs.last {
                        return true
                    }
                    if case .item(let itemID) = id {
                        return self.itemsByID[itemID] != nextByID[itemID]
                    }
                    return false
                }

                itemsByID.merge(nextByID) { _, incoming in incoming }
                renderedIDs = nextIDs
                listLayout.resolveViewportOffset = { [weak self] in
                    guard let self, let anchor else { return nil }
                    return self.contentOffsetPreservingViewportAnchor(anchor)
                }
                listLayout.updateMetrics(
                    insets: incoming.contentInsets,
                    spacing: incoming.itemSpacing
                )
                var snapshot = NSDiffableDataSourceSnapshot<
                    InfiniteListSection, RenderID
                >()
                snapshot.appendSections([.content])
                snapshot.appendItems(nextIDs)
                snapshot.reconfigureItems(changedIDs)
                await dataSource.apply(snapshot, animatingDifferences: false)
                listLayout.resolveViewportOffset = nil
                itemsByID = nextByID
                renderedPresentation = incoming
                guard !Task.isCancelled else { return }
                applyPendingScroll()
            }
        }
    }

    func stopRendering() {
        onBoundaryReached = nil
        onVisibleItemsChanged = nil
        onRefresh = nil
        pendingPresentation = nil
        renderingTask?.cancel()
        visibilityTask?.cancel()
        visibilityTask = nil
        listLayout.resolveViewportOffset = nil
    }

    override func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        hasUserInteracted = true
        lastRequestedBoundary = nil
        pendingScrollTarget = nil
        listLayout.pinnedEdge = nil
        scheduleVisibleItemsUpdate()
    }

    override func scrollViewDidScroll(_ scrollView: UIScrollView) {
        // Refresh inset animations also move the viewport without a user drag.
        scheduleVisibleItemsUpdate()
    }

    override func scrollViewDidChangeAdjustedContentInset(_ scrollView: UIScrollView) {
        scheduleVisibleItemsUpdate()
    }

    override func scrollViewDidEndDragging(
        _ scrollView: UIScrollView,
        willDecelerate decelerate: Bool
    ) {
        if !decelerate { publishVisibleItems() }
    }

    override func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        publishVisibleItems()
    }

    // After refreshing or resizing rows, check the settled viewport before loading more.
    private func scheduleVisibleItemsUpdate() {
        guard visibilityTask == nil else { return }
        visibilityTask = Task { [weak self] in
            await Task.yield()
            guard !Task.isCancelled, let self else { return }
            visibilityTask = nil
            publishVisibleItems()
        }
    }

    // Placeholders never qualify as data boundaries or visible business items.
    private func publishVisibleItems() {
        guard renderingTask == nil, collectionView.window != nil,
              let presentation = renderedPresentation else { return }
        let visibleRect = collectionView.bounds.inset(
            by: collectionView.adjustedContentInset
        )
        guard !visibleRect.isEmpty else { return }
        var visibleIDs: Set<Item.ID> = []
        for indexPath in collectionView.indexPathsForVisibleItems {
            guard case .item(let id) = dataSource.itemIdentifier(for: indexPath),
                  let attributes = collectionView.collectionViewLayout
                    .layoutAttributesForItem(at: indexPath) else { continue }
            let overlap = attributes.frame.intersection(visibleRect)
            let possibleHeight = min(attributes.frame.height, visibleRect.height)
            guard !overlap.isNull, !overlap.isEmpty, possibleHeight > .zero else {
                continue
            }
            let percent = overlap.height / possibleHeight
                * InfiniteListDefaults.fullPercent
            if percent >= presentation.boundaryVisiblePercent {
                visibleIDs.insert(id)
            }
        }
        if lastPublishedVisibleIDs != visibleIDs {
            lastPublishedVisibleIDs = visibleIDs
            onVisibleItemsChanged?(visibleIDs)
        }
        // Do not load another page while the user is pulling down to refresh.
        let isPullingToRefresh = onRefresh != nil
            && collectionView.contentOffset.y < -collectionView.adjustedContentInset.top
        guard canRequestNextPage, !isRefreshingContent,
              collectionView.refreshControl?.isRefreshing != true,
              !isPullingToRefresh, !waitForInteraction || hasUserInteracted,
              PaginationBoundary.isBoundaryVisible(
                items: presentation.items,
                visibleIDs: visibleIDs,
                edge: presentation.mode.paginationEdge
              ),
              let boundaryID = presentation.mode == .standard
                ? presentation.items.last?.id : presentation.items.first?.id,
              boundaryID != lastRequestedBoundary else { return }
        if onBoundaryReached?() == true { lastRequestedBoundary = boundaryID }
    }

    private func applyPendingScroll() {
        guard let target = pendingScrollTarget, collectionView.window != nil,
              collectionView.bounds.height > .zero,
              let items = renderedPresentation?.items, !items.isEmpty else { return }
        let id: Item.ID
        let position: UICollectionView.ScrollPosition
        switch target {
        case .start:
            guard let first = items.first else { return }
            id = first.id
            position = .top
        case .end:
            guard let last = items.last else { return }
            id = last.id
            position = .bottom
        case .item(let requestedID):
            id = requestedID
            position = .centeredVertically
        }
        pendingScrollTarget = nil
        guard let path = dataSource.indexPath(for: .item(id)) else { return }
        collectionView.layoutIfNeeded()
        collectionView.scrollToItem(at: path, at: position, animated: false)
    }

    private func captureViewportAnchor() -> InfiniteListViewportAnchor<Item.ID>? {
        guard isViewLoaded, collectionView.window != nil else { return nil }
        collectionView.layoutIfNeeded()
        let visibleRect = collectionView.bounds.inset(
            by: collectionView.adjustedContentInset
        )
        for path in collectionView.indexPathsForVisibleItems.sorted() {
            guard case .item(let id) = dataSource.itemIdentifier(for: path),
                  let attributes = listLayout.layoutAttributesForItem(at: path),
                  attributes.frame.intersects(visibleRect) else { continue }
            return InfiniteListViewportAnchor(
                itemID: id,
                distanceFromViewportTop: attributes.frame.minY - visibleRect.minY
            )
        }
        // If only skeletons are visible, keep the nearest existing data boundary.
        guard let presentation = renderedPresentation,
              let id = presentation.mode == .reverse
                ? presentation.items.first?.id : presentation.items.last?.id,
              let path = dataSource.indexPath(for: .item(id)),
              let attributes = listLayout.layoutAttributesForItem(at: path) else {
            return nil
        }
        return InfiniteListViewportAnchor(
            itemID: id,
            distanceFromViewportTop: attributes.frame.minY - visibleRect.minY
        )
    }

    private func contentOffsetPreservingViewportAnchor(
        _ anchor: InfiniteListViewportAnchor<Item.ID>
    ) -> CGPoint? {
        guard let path = dataSource.indexPath(for: .item(anchor.itemID)),
              let attributes = listLayout.layoutAttributesForItem(at: path) else {
            return nil
        }
        let inset = collectionView.adjustedContentInset
        let requestedY = attributes.frame.minY
            - anchor.distanceFromViewportTop - inset.top
        let minimumY = -inset.top
        let maximumY = max(
            minimumY,
            listLayout.collectionViewContentSize.height
                - collectionView.bounds.height + inset.bottom
        )
        return CGPoint(
            x: collectionView.contentOffset.x,
            y: min(max(requestedY, minimumY), maximumY)
        )
    }
}
