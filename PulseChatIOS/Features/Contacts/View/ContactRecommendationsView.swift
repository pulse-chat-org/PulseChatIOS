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
            }
            ForEach(viewModel.recommendations) { person in
                HStack {
                    Text(person.username)
                    Spacer()
                    if viewModel.addingUserID == person.userId {
                        ProgressView()
                    }
                    Button(AppText.Contacts.addAction) {
                        addContactAndDismiss(userID: person.userId)
                    }
                    .buttonStyle(.borderless)
                    .disabled(viewModel.isLoading || addTask != nil)
                }
            }
            if viewModel.isLoading { ProgressView() }
            if let error = viewModel.loadError ?? viewModel.addError {
                InlineErrorView(message: error)
            }
            if viewModel.loadError != nil {
                Button(AppText.Actions.retry) {
                    Task { await viewModel.loadRecommendations() }
                }
                .disabled(viewModel.isLoading || addTask != nil)
            }
        }
        .appScreen()
        .navigationTitle(AppText.Contacts.recommendationsTitle)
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
