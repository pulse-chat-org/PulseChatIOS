import SwiftUI

struct ConversationsView: View {
    @Environment(AppSession.self) private var session
    @State private var viewModel: ConversationsViewModel
    @State private var selectedConversationID: String?

    init(requestExecutor: AuthenticatedRequestExecutor) {
        _viewModel = State(initialValue: ConversationsViewModel(
            requestExecutor: requestExecutor
        ))
    }

    var body: some View {
        VStack(spacing: AppLayout.small) {
            if !viewModel.hasLoaded && viewModel.loadError == nil {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                InfiniteList(
                    items: viewModel.conversations,
                    datasetID: AppText.Conversations.title,
                    mode: .standard,
                    itemSpacing: AppLayout.small,
                    pageSize: PaginationConstants.pageSize,
                    hasMore: viewModel.nextCursor != nil,
                    isLoadingMore: viewModel.isLoading,
                    pageError: viewModel.pageError,
                    waitForInteraction: false,
                    fetchNextPage: { size in
                        guard let cursor = viewModel.nextCursor else { return }
                        await viewModel.loadPage(cursor: cursor, pageSize: size)
                    },
                    itemContent: { conversation in
                        Button {
                            selectedConversationID = conversation.id
                        } label: {
                            conversationRow(conversation)
                                .padding(.horizontal, AppLayout.medium)
                                .padding(.vertical, AppLayout.small)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    },
                    emptyContent: {
                        if viewModel.hasLoaded {
                            Text(AppText.Conversations.empty)
                                .foregroundStyle(Color(.textSecondary))
                        }
                    },
                    separatorContent: { Divider() }
                )
            }

            RetryActionView(
                error: viewModel.loadError,
                isDisabled: viewModel.isLoading
            ) {
                await viewModel.loadPage(
                    cursor: nil,
                    pageSize: PaginationConstants.pageSize
                )
            }
            .padding(.horizontal, AppLayout.medium)
        }
        .appScreen()
        .toolbarVisibility(.hidden, for: .tabBar)
        .navigationTitle(AppText.Conversations.title)
        .navigationDestination(item: $selectedConversationID) { id in
            if let conversation = viewModel.conversations.first(where: { $0.id == id }) {
                DirectConversationView(
                    conversation: conversation,
                    requestExecutor: session.authenticatedRequestExecutor
                )
                .id(id)
            }
        }
        .task {
            await viewModel.loadPage(
                cursor: nil,
                pageSize: PaginationConstants.pageSize
            )
        }
    }

    private func conversationRow(_ conversation: ConversationResponseDTO) -> some View {
        let username = conversation.otherUsername
            ?? conversation.title
            ?? AppText.Chat.title

        return HStack(spacing: AppLayout.medium) {
            PersonRowView(
                displayName: PersonNameFormatter.displayName(
                    username: username,
                    firstName: conversation.otherFirstName,
                    lastName: conversation.otherLastName
                ),
                username: username,
                avatarURL: conversation.otherAvatarUrl
            )

            if conversation.unreadCount > 0 {
                Text(conversation.unreadCount, format: .number)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color(.brandPrimary))
            }
        }
    }
}
