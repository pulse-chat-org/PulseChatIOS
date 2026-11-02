import SwiftUI
import Foundation

struct ContactsView: View {
    @State private var viewModel: ContactsViewModel
    @Environment(AppSession.self) private var session
    @State private var reloadID = UUID()
    @State private var searchText = ""
    @State private var selectedContact: ContactResponseDTO?

    init(requestExecutor: AuthenticatedRequestExecutor) {
        _viewModel = State(initialValue: ContactsViewModel(
            requestExecutor: requestExecutor
        ))
    }

    private var normalizedSearchText: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private var loadIdentity: ContactsLoadIdentity {
        ContactsLoadIdentity(query: normalizedSearchText, reloadID: reloadID)
    }

    private var matchesCurrentSearch: Bool {
        viewModel.query == normalizedSearchText
    }

    private var isInitialLoading: Bool {
        !matchesCurrentSearch
            || (!viewModel.hasLoadedCurrentQuery && viewModel.loadError == nil)
    }

    private var canLoadMoreContacts: Bool {
        matchesCurrentSearch && viewModel.hasMoreContacts
            && viewModel.loadError == nil && !viewModel.isLoading
    }

    private var isRefreshingContacts: Bool {
        viewModel.hasLoadedCurrentQuery && viewModel.isLoading
    }

    private var isShowingProfile: Binding<Bool> {
        Binding(
            get: { selectedContact != nil },
            set: { if !$0 { selectedContact = nil } }
        )
    }

    // The feature keeps cursor/search-page rules; InfiniteList owns the task.
    private func fetchNextContactsPage(pageSize: Int) async {
        guard matchesCurrentSearch, !viewModel.isLoading else { return }
        await viewModel.loadNextContactsPage(pageSize: pageSize)
    }

    private var searchField: some View {
        HStack(spacing: AppLayout.small) {
            Image(systemName: ContactActionSymbols.search)
                .foregroundStyle(Color(.textSecondary))
                .accessibilityHidden(true)
            TextField(AppText.Contacts.searchPrompt, text: $searchText)
                .textFieldStyle(.plain)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .accessibilityLabel(AppText.Contacts.searchPrompt)
            if !searchText.isEmpty {
                Button {
                    searchText.removeAll()
                } label: {
                    Image(systemName: ContactActionSymbols.clearSearch)
                        .foregroundStyle(Color(.textSecondary))
                        .frame(minWidth: AppLayout.tapTarget, minHeight: AppLayout.tapTarget)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(AppText.Contacts.clearSearch)
            }
        }
        .padding(.horizontal, AppLayout.medium)
        .frame(minHeight: AppLayout.controlHeight)
        .background(Color(.surfaceMuted))
        .clipShape(RoundedRectangle(cornerRadius: AppLayout.cornerRadius))
        .padding(.horizontal, AppLayout.medium)
        .padding(.vertical, AppLayout.small)
    }

    var body: some View {
        VStack(spacing: .zero) {
            searchField

            InfiniteList(
                items: matchesCurrentSearch ? viewModel.displayedContacts : [],
                datasetID: loadIdentity,
                pageSize: PaginationConstants.pageSize,
                hasMore: canLoadMoreContacts,
                isInitialLoading: isInitialLoading,
                isLoadingMore: viewModel.isLoadingNextPage,
                isRefreshing: isRefreshingContacts,
                pageError: matchesCurrentSearch ? viewModel.pageLoadError : nil,
                waitForInteraction: ContactPagingConstants.waitsForPagingInteraction,
                fetchNextPage: { size in
                    await fetchNextContactsPage(pageSize: size)
                },
                onRefresh: {
                    await viewModel.loadContacts(
                        matching: normalizedSearchText,
                        pageSize: PaginationConstants.pageSize
                    )
                },
                itemContent: { contact in
                    Button {
                        selectedContact = contact
                    } label: {
                        HStack(spacing: AppLayout.small) {
                            PersonRowView(
                                displayName: PersonNameFormatter.displayName(
                                    username: contact.username,
                                    firstName: contact.firstName,
                                    lastName: contact.lastName,
                                    alias: contact.alias
                                ),
                                username: contact.username,
                                avatarURL: contact.avatarUrl
                            )
                            Image(systemName: ContactActionSymbols.openProfile)
                                .font(.footnote)
                                .foregroundStyle(Color(.textSecondary))
                        }
                        .foregroundStyle(Color(.brandPrimary))
                        .padding(.horizontal, ContactRowLayout.horizontalInset)
                        .padding(.vertical, ContactRowLayout.verticalInset)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                },
                emptyContent: {
                    if viewModel.hasLoadedCurrentQuery {
                        Text(viewModel.emptyMessage)
                            .foregroundStyle(Color(.textSecondary))
                            .padding(AppLayout.medium)
                    }
                },
                separatorContent: {
                    Rectangle()
                        .fill(Color(.appBorder))
                        .frame(height: AppLayout.borderWidth)
                }
            )

            RetryActionView(
                error: viewModel.loadError,
                isDisabled: viewModel.isLoading
            ) {
                await viewModel.loadContacts(
                    matching: normalizedSearchText,
                    pageSize: PaginationConstants.pageSize
                )
            }
            .id(loadIdentity)
            .padding(.horizontal, AppLayout.medium)
        }
        .appScreen()
        .navigationTitle(AppText.Contacts.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                NavigationLink {
                    ContactRecommendationsView(
                        requestExecutor: session.authenticatedRequestExecutor,
                        onContactAdded: { reloadID = UUID() }
                    )
                } label: {
                    Label(
                        AppText.Contacts.recommendationsTitle,
                        systemImage: ContactActionSymbols.addContact
                    )
                    .labelStyle(.iconOnly)
                }
                .help(AppText.Contacts.recommendationsTitle)
            }
            
            ToolbarItem(placement: .primaryAction) {
                NavigationLink {
                    ConversationsView(
                        requestExecutor: session.authenticatedRequestExecutor
                    )
                } label: {
                    Label(
                        AppText.Conversations.title,
                        systemImage: ChatActionSymbols.openConversations
                    )
                    .labelStyle(.iconOnly)
                }
            }
        }
        .navigationDestination(isPresented: isShowingProfile) {
            if let selectedContact {
                PublicUserProfileView(
                    userID: selectedContact.contactUserId,
                    requestExecutor: session.authenticatedRequestExecutor,
                    onContactDeleted: { reloadID = UUID() }
                )
                .id(selectedContact.contactUserId)
            }
        }
        .task(id: loadIdentity) {
            await viewModel.loadContacts(
                matching: normalizedSearchText,
                waitsForTyping: true,
                pageSize: PaginationConstants.pageSize
            )
        }
    }
}
