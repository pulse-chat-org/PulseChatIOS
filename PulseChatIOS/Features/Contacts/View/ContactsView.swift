import SwiftUI
import Foundation

struct ContactsView: View {
    @State private var viewModel: ContactsViewModel
    @Environment(AppSession.self) private var session
    @State private var reloadID = UUID()

    init(requestExecutor: AuthenticatedRequestExecutor) {
        _viewModel = State(
            initialValue: ContactsViewModel(requestExecutor: requestExecutor)
        )
    }

    var body: some View {
        List {
            if let page = viewModel.page {
                if page.items.isEmpty {
                    Text(AppText.Contacts.emptyMessage)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(page.items) { contact in
                        NavigationLink {
                            PublicUserProfileView(
                                userID: contact.contactUserId,
                                requestExecutor: session.authenticatedRequestExecutor,
                                onContactDeleted: {
                                    reloadID = UUID()
                                }
                            )
                            .id(contact.contactUserId)
                        } label: {
                            Text(contact.alias ?? contact.username)
                        }
                    }
                }
            }

            if viewModel.isLoading {
                ProgressView()
            }

            if let error = viewModel.loadError {
                Section {
                    InlineErrorView(message: error)
                    Button(AppText.Actions.retry) {
                        Task { await viewModel.loadFirstContactsPage() }
                    }
                    .disabled(viewModel.isLoading)
                }
            }
        }
        .appScreen()
        .navigationTitle(AppText.Contacts.title)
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
                }
            }
        }
        .task(id: reloadID) {
            await viewModel.loadFirstContactsPage()
        }
        .refreshable { await viewModel.loadFirstContactsPage() }
    }
}
