import SwiftUI

struct ContactRecommendationsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ContactRecommendationsViewModel
    @State private var addTask: Task<Void, Never>?
    private let onContactAdded: @MainActor () -> Void

    init(
        requestExecutor: AuthenticatedRequestExecutor,
        onContactAdded: @escaping @MainActor () -> Void
    ) {
        self.onContactAdded = onContactAdded
        _viewModel = State(initialValue:
            ContactRecommendationsViewModel(requestExecutor: requestExecutor)
        )
    }

    var body: some View {
        List {
            if viewModel.hasLoaded && viewModel.recommendations.isEmpty {
                Text(AppText.Contacts.recommendationsEmpty)
                    .foregroundStyle(Color(.textSecondary))
            }
            ForEach(viewModel.recommendations) { person in
                HStack(spacing: AppLayout.medium) {
                    PersonRowView(
                        displayName: PersonNameFormatter.displayName(
                            username: person.username,
                            firstName: person.firstName,
                            lastName: person.lastName
                        ),
                        username: person.username,
                        avatarURL: person.avatarUrl
                    )
                    Button {
                        addContactAndDismiss(userID: person.userId)
                    } label: {
                        ActionLoadingLabel(
                            isLoading: viewModel.addingUserID == person.userId,
                            title: AppText.Contacts.addAction
                        ) {
                            Label(
                                AppText.Contacts.addAction,
                                systemImage: ContactActionSymbols.addContact
                            )
                            .labelStyle(.iconOnly)
                        }
                        .frame(
                            minWidth: AppLayout.tapTarget,
                            minHeight: AppLayout.tapTarget
                        )
                    }
                    .buttonStyle(.borderless)
                    .help(AppText.Contacts.addAction)
                    .disabled(viewModel.isLoading || addTask != nil)
                }
                .personListRow()
            }
            if !viewModel.hasLoaded && viewModel.loadError == nil {
                SkeletonPersonListView(showsAction: true)
            }
            if let error = viewModel.addError {
                InlineErrorView(message: error)
            }
            RetryActionView(
                error: viewModel.loadError,
                isDisabled: viewModel.isLoading || addTask != nil
            ) {
                await viewModel.loadRecommendations()
            }
        }
        .listStyle(.plain)
        .appScreen()
        .toolbarVisibility(.hidden, for: .tabBar)
        .navigationTitle(AppText.Contacts.recommendationsTitle)
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.loadRecommendations() }
        .refreshable { await viewModel.loadRecommendations() }
        .onDisappear { addTask?.cancel() }
    }

    private func addContactAndDismiss(userID: String) {
        guard addTask == nil else { return }
        addTask = Task {
            defer { addTask = nil }
            let added = await viewModel.addContact(userID: userID)
            guard !Task.isCancelled, added else { return }
            onContactAdded()
            dismiss()
        }
    }
}
