import SwiftUI

struct DirectConversationView: View {
    @State private var viewModel: DirectConversationViewModel
    @State private var latestScrollRequest = 0
    @State private var isScreenActive = false
    private let datasetID: String

    init(contactID: String, requestExecutor: AuthenticatedRequestExecutor) {
        self.datasetID = contactID
        _viewModel = State(initialValue: DirectConversationViewModel(
            contactID: contactID,
            requestExecutor: requestExecutor
        ))
    }

    init(
        conversation: ConversationResponseDTO,
        requestExecutor: AuthenticatedRequestExecutor
    ) {
        self.datasetID = conversation.id
        _viewModel = State(initialValue: DirectConversationViewModel(
            conversation: conversation,
            requestExecutor: requestExecutor
        ))
    }

    private var canLoadOlderMessages: Bool {
        viewModel.historyPage?.hasMore == true
            && viewModel.loadError == nil
    }

    // InfiniteList owns this paging task; the feature only supplies the API action.
    private func fetchOlderMessages(pageSize: Int) async {
        guard isScreenActive, !viewModel.isHistoryRequestRunning,
              let cursor = viewModel.historyPage?.nextCursor else { return }
        _ = await viewModel.loadMessageHistory(cursor: cursor, pageSize: pageSize)
    }

    var body: some View {
        VStack(spacing: .zero) {
            InfiniteList(
                items: viewModel.messages,
                datasetID: datasetID,
                mode: .reverse,
                contentInsets: EdgeInsets(
                    top: AppLayout.medium,
                    leading: AppLayout.medium,
                    bottom: AppLayout.medium,
                    trailing: AppLayout.medium
                ),
                itemSpacing: AppLayout.small,
                pageSize: MessageHistoryConstants.pageSize,
                hasMore: canLoadOlderMessages,
                isInitialLoading: !viewModel.hasLoadedHistory
                    && viewModel.loadError == nil,
                isLoadingMore: viewModel.isLoadingOlderMessages,
                pageError: viewModel.olderLoadError,
                scrollRequest: InfiniteListScrollRequest(
                    sequence: latestScrollRequest,
                    target: .end
                ),
                fetchNextPage: { size in
                    await fetchOlderMessages(pageSize: size)
                },
                itemContent: { message in
                    MessageRowView(message: message)
                },
                emptyContent: {
                    if viewModel.hasLoadedHistory {
                        Text(AppText.Chat.emptyHistory)
                            .foregroundStyle(Color(.textSecondary))
                            .padding(AppLayout.medium)
                    }
                },
                separatorContent: { EmptyView() }
            )

            RetryActionView(error: viewModel.loadError, isDisabled: viewModel.isLoading) {
                _ = await viewModel.loadMessageHistory(
                    cursor: nil,
                    pageSize: MessageHistoryConstants.pageSize
                )
            }
            .padding(.horizontal, AppLayout.medium)
        }
        .appScreen()
        .toolbarVisibility(.hidden, for: .tabBar)
        .navigationTitle(viewModel.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                if !viewModel.messages.isEmpty {
                    Button {
                        latestScrollRequest &+= 1
                    } label: {
                        Image(systemName: ChatActionSymbols.latest)
                            .frame(
                                width: AppLayout.tapTarget,
                                height: AppLayout.tapTarget
                            )
                    }
                    .accessibilityLabel(AppText.Chat.latestAction)
                    .help(AppText.Chat.latestAction)
                    .tint(Color(.brandPrimary))
                }
            }
        }
        .onAppear { isScreenActive = true }
        .onDisappear { isScreenActive = false }
        .task {
            guard !viewModel.hasLoadedHistory else { return }
            _ = await viewModel.loadMessageHistory(
                cursor: nil,
                pageSize: MessageHistoryConstants.pageSize
            )
        }
    }
}
