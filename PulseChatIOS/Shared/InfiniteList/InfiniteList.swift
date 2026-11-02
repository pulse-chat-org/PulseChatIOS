import SwiftUI

@MainActor
struct InfiniteList<
    Item: Identifiable & Equatable,
    DatasetID: Hashable,
    Row: View,
    Skeleton: View,
    Empty: View,
    Separator: View
>: View where Item.ID: Sendable {
    let items: [Item]
    let datasetID: DatasetID
    let mode: InfiniteListMode
    let contentInsets: EdgeInsets
    let itemSpacing: CGFloat
    let boundaryVisiblePercent: CGFloat
    let pageSize: Int
    let hasMore: Bool
    let isInitialLoading: Bool
    let isLoadingMore: Bool
    let isRefreshing: Bool
    let pageError: String?
    let loadingPlaceholderCount: Int
    let waitForInteraction: Bool
    let contentRevision: Int
    let scrollRequest: InfiniteListScrollRequest<Item.ID>?
    let fetchNextPage: (Int) async -> Void
    let onRefresh: (() async -> Void)?
    let onVisibleItemsChanged: ((Set<Item.ID>) -> Void)?
    let itemContent: (Item) -> Row
    let skeletonContent: (Int) -> Skeleton
    let emptyContent: () -> Empty
    let separatorContent: () -> Separator

    @State private var pageTask: Task<Void, Never>?
    @State private var refreshTask: Task<Void, Never>?
    @State private var isRetryingPage = false

    init(
        items: [Item],
        datasetID: DatasetID,
        mode: InfiniteListMode = .standard,
        contentInsets: EdgeInsets = EdgeInsets(),
        itemSpacing: CGFloat = .zero,
        boundaryVisiblePercent: CGFloat = InfiniteListDefaults.boundaryVisiblePercent,
        pageSize: Int = InfiniteListDefaults.pageSize,
        hasMore: Bool,
        isInitialLoading: Bool = false,
        isLoadingMore: Bool = false,
        isRefreshing: Bool = false,
        pageError: String? = nil,
        loadingPlaceholderCount: Int = InfiniteListDefaults.loadingPlaceholderCount,
        waitForInteraction: Bool = true,
        contentRevision: Int = InfiniteListDefaults.initialContentRevision,
        scrollRequest: InfiniteListScrollRequest<Item.ID>? = nil,
        fetchNextPage: @escaping (Int) async -> Void,
        onRefresh: (() async -> Void)? = nil,
        onVisibleItemsChanged: ((Set<Item.ID>) -> Void)? = nil,
        @ViewBuilder itemContent: @escaping (Item) -> Row,
        @ViewBuilder skeletonContent: @escaping (Int) -> Skeleton = { _ in EmptyView() },
        @ViewBuilder emptyContent: @escaping () -> Empty,
        @ViewBuilder separatorContent: @escaping () -> Separator
    ) {
        precondition(pageSize > .zero)
        precondition(loadingPlaceholderCount >= .zero)
        precondition(
            boundaryVisiblePercent >= .zero
                && boundaryVisiblePercent <= InfiniteListDefaults.fullPercent
        )
        precondition(itemSpacing >= .zero)
        self.items = items
        self.datasetID = datasetID
        self.mode = mode
        self.contentInsets = contentInsets
        self.itemSpacing = itemSpacing
        self.boundaryVisiblePercent = boundaryVisiblePercent
        self.pageSize = pageSize
        self.hasMore = hasMore
        self.isInitialLoading = isInitialLoading
        self.isLoadingMore = isLoadingMore
        self.isRefreshing = isRefreshing
        self.pageError = pageError
        self.loadingPlaceholderCount = loadingPlaceholderCount
        self.waitForInteraction = waitForInteraction
        self.contentRevision = contentRevision
        self.scrollRequest = scrollRequest
        self.fetchNextPage = fetchNextPage
        self.onRefresh = onRefresh
        self.onVisibleItemsChanged = onVisibleItemsChanged
        self.itemContent = itemContent
        self.skeletonContent = skeletonContent
        self.emptyContent = emptyContent
        self.separatorContent = separatorContent
    }

    private var canRequestNextPage: Bool {
        hasMore && !isInitialLoading && !isLoadingMore && !isRefreshing
            && pageTask == nil && refreshTask == nil && pageError == nil
    }

    private var presentation: InfiniteListPresentation<Item> {
        InfiniteListPresentation(
            items: items,
            mode: mode,
            placeholderCount: isInitialLoading || isLoadingMore || pageTask != nil
                ? loadingPlaceholderCount : .zero,
            contentInsets: NSDirectionalEdgeInsets(
                top: contentInsets.top,
                leading: contentInsets.leading,
                bottom: contentInsets.bottom,
                trailing: contentInsets.trailing
            ),
            itemSpacing: itemSpacing,
            boundaryVisiblePercent: boundaryVisiblePercent,
            contentRevision: contentRevision
        )
    }

    var body: some View {
        VStack(spacing: .zero) {
            InfiniteListCollectionView(
                presentation: presentation,
                scrollRequest: scrollRequest,
                canRequestNextPage: canRequestNextPage,
                waitForInteraction: waitForInteraction,
                isRefreshing: isRefreshing || refreshTask != nil,
                onBoundaryReached: { requestNextPage(isRetry: false) },
                onVisibleItemsChanged: onVisibleItemsChanged,
                onRefresh: onRefresh == nil ? nil : { requestRefresh() },
                itemContent: itemContent,
                skeletonContent: skeletonContent,
                separatorContent: separatorContent
            )
            .id(datasetID)
            .overlay {
                if items.isEmpty && !isInitialLoading
                    && !isLoadingMore && pageTask == nil {
                    emptyContent()
                }
            }
            if pageError != nil || isRetryingPage {
                VStack(spacing: AppLayout.small) {
                    if let pageError { InlineErrorView(message: pageError) }
                    Button {
                        _ = requestNextPage(isRetry: true)
                    } label: {
                        ActionLoadingLabel(
                            isLoading: isRetryingPage,
                            title: AppText.Actions.retry
                        ) {
                            Text(AppText.Actions.retry)
                        }
                    }
                    .buttonStyle(SecondaryActionButtonStyle())
                    .disabled(
                        pageTask != nil || refreshTask != nil
                            || isInitialLoading || isLoadingMore || isRefreshing
                    )
                }
                .padding(AppLayout.medium)
            }
        }
        .onChange(of: datasetID) { cancelRequests() }
        .onDisappear { cancelRequests() }
    }

    // Own exactly one next-page task, including manual Retry.
    private func requestNextPage(isRetry: Bool) -> Bool {
        guard hasMore, !isInitialLoading, !isLoadingMore, !isRefreshing,
              pageTask == nil, refreshTask == nil,
              isRetry || pageError == nil else { return false }
        isRetryingPage = isRetry
        pageTask = Task {
            defer {
                pageTask = nil
                isRetryingPage = false
            }
            await fetchNextPage(pageSize)
        }
        return true
    }

    // Refresh cancels and joins paging before replacing the current dataset.
    private func requestRefresh() {
        guard let onRefresh, refreshTask == nil,
              !isInitialLoading, !isRefreshing else { return }
        let runningPageTask = pageTask
        runningPageTask?.cancel()
        refreshTask = Task {
            defer { refreshTask = nil }
            await runningPageTask?.value
            guard !Task.isCancelled else { return }
            await onRefresh()
        }
    }

    private func cancelRequests() {
        pageTask?.cancel()
        refreshTask?.cancel()
    }
}
