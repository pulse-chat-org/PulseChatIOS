import SwiftUI

struct PublicUserProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: PublicUserProfileViewModel
    @State private var isShowingDeleteConfirmation = false
    @State private var deleteTask: Task<Void, Never>?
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

    var body: some View {
        Form {
            if let profile = viewModel.profile {
                Section {
                    ProfileAvatarView(urlString: profile.avatarUrl)
                        .frame(maxWidth: .infinity)
                    LabeledContent(AppText.Account.username, value: profile.username)
                    if let firstName = profile.firstName {
                        LabeledContent(AppText.Account.firstName, value: firstName)
                    }
                    if let lastName = profile.lastName {
                        LabeledContent(AppText.Account.lastName, value: lastName)
                    }
                }
                if viewModel.relationship?.contact != nil {
                    Section {
                        Button(role: .destructive) {
                            isShowingDeleteConfirmation = true
                        } label: {
                            Text(AppText.PublicProfile.removeContactAction)
                        }
                        .disabled(viewModel.isLoading || deleteTask != nil)
                    }
                } else if viewModel.relationship != nil {
                    Section {
                        Text(AppText.PublicProfile.notInContacts)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            if viewModel.isLoading || viewModel.isDeletingContact {
                ProgressView()
            }
            if let error = viewModel.loadError
                ?? viewModel.relationshipError
                ?? viewModel.deleteError {
                Section {
                    Text(error).foregroundStyle(.secondary)
                    Button(AppText.PublicProfile.retry) {
                        Task { await viewModel.loadPublicProfile() }
                    }
                    .disabled(viewModel.isLoading || deleteTask != nil)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color(.appBackground))
        .foregroundStyle(.primary)
        .tint(Color(.brandPrimary))
        .navigationTitle(AppText.PublicProfile.title)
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
        .task { await viewModel.loadPublicProfile() }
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
