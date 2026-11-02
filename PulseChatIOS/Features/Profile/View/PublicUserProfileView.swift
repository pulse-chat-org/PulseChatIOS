import SwiftUI

struct PublicUserProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppSession.self) private var session
    @State private var viewModel: PublicUserProfileViewModel
    @State private var chatContactID: String?
    @State private var isShowingDeleteConfirmation = false
    @State private var deleteTask: Task<Void, Never>?
    @State private var hasCompletedInitialLoad = false
    private let onContactDeleted: @MainActor () -> Void

    init(
        userID: String,
        requestExecutor: AuthenticatedRequestExecutor,
        onContactDeleted: @escaping @MainActor () -> Void
    ) {
        self.onContactDeleted = onContactDeleted
        _viewModel = State(initialValue: PublicUserProfileViewModel(
            userID: userID,
            requestExecutor: requestExecutor
        ))
    }

    private var isContactActionDisabled: Bool {
        viewModel.isLoading || deleteTask != nil
            || viewModel.loadError != nil || viewModel.relationshipError != nil
    }

    var body: some View {
        List {
            if let profile = viewModel.profile {
                Section {
                    ProfileHeaderView(
                        username: profile.username,
                        firstName: profile.firstName,
                        lastName: profile.lastName,
                        avatarURL: profile.avatarUrl
                    ) {
                        if let contact = viewModel.relationship?.contact {
                            Button {
                                chatContactID = contact.id
                            } label: {
                                Label(AppText.Chat.openAction, systemImage: ChatActionSymbols.openConversation)
                                    .labelStyle(.iconOnly)
                                    .frame(minWidth: AppLayout.tapTarget, minHeight: AppLayout.tapTarget)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.borderless)
                            .disabled(isContactActionDisabled)
                        }
                    }
                    .listRowSeparator(.hidden)
                }
                Section(AppText.Profile.accountSection) {
                    LabeledContent(AppText.Account.username, value: profile.username)
                }
                Section(AppText.Profile.personalSection) {
                    LabeledContent(
                        AppText.Account.firstName,
                        value: profile.firstName ?? AppText.Profile.notProvided
                    )
                    LabeledContent(
                        AppText.Account.lastName,
                        value: profile.lastName ?? AppText.Profile.notProvided
                    )
                }
                if let contact = viewModel.relationship?.contact {
                    Section(AppText.PublicProfile.relationshipSection) {
                        LabeledContent(
                            AppText.PublicProfile.alias,
                            value: contact.alias ?? AppText.Profile.notProvided
                        )
                        Button(role: .destructive) {
                            isShowingDeleteConfirmation = true
                        } label: {
                            ActionLoadingLabel(
                                isLoading: deleteTask != nil,
                                title: AppText.PublicProfile.removeContactAction
                            ) {
                                Text(AppText.PublicProfile.removeContactAction)
                            }
                        }
                        .disabled(isContactActionDisabled)
                    }
                } else if viewModel.relationship != nil {
                    Section {
                        Text(AppText.PublicProfile.notInContacts)
                            .foregroundStyle(Color(.textSecondary))
                    }
                }
            } else if viewModel.loadError == nil {
                ProfileSkeletonView(showsPrivateFields: false)
            }
            if !hasCompletedInitialLoad && viewModel.isLoading && viewModel.relationship == nil {
                SkeletonBlockView(
                    width: LoadingLayout.titleWidth,
                    height: LoadingLayout.titleHeight
                )
            }
            Section {
                RetryActionView(
                    error: viewModel.loadError ?? viewModel.relationshipError ?? viewModel.deleteError,
                    isDisabled: viewModel.isLoading || deleteTask != nil
                ) {
                    await viewModel.loadPublicProfile()
                }
            }
        }
        .listStyle(.plain)
        .appScreen()
        .toolbarVisibility(.hidden, for: .tabBar)
        .navigationTitle(AppText.PublicProfile.title)
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(item: $chatContactID) { contactID in
            DirectConversationView(
                contactID: contactID,
                requestExecutor: session.authenticatedRequestExecutor
            )
            .id(contactID)
        }
        .confirmationDialog(
            AppText.PublicProfile.removeContactTitle,
            isPresented: $isShowingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button(AppText.PublicProfile.removeContactAction, role: .destructive) {
                deleteContactAndDismiss()
            }
            Button(AppText.Actions.cancel, role: .cancel) {}
        } message: {
            Text(AppText.PublicProfile.removeContactMessage)
        }
        .task {
            await viewModel.loadPublicProfile()
            guard !Task.isCancelled else { return }
            hasCompletedInitialLoad = true
        }
        .refreshable { await viewModel.loadPublicProfile() }
        .onDisappear { deleteTask?.cancel() }
    }

    private func deleteContactAndDismiss() {
        guard deleteTask == nil else { return }
        deleteTask = Task {
            defer { deleteTask = nil }
            let deleted = await viewModel.deleteCurrentContact()
            guard !Task.isCancelled, deleted else { return }
            onContactDeleted()
            dismiss()
        }
    }
}
