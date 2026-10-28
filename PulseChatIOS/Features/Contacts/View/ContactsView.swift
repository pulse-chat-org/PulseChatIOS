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
                        .foregroundStyle(Color(.textSecondary))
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
                        }
                        .personListRow()
                    }
                }
            }

            if viewModel.page == nil && viewModel.loadError == nil {
                SkeletonPersonListView()
            }

            Section {
                RetryActionView(error: viewModel.loadError, isDisabled: viewModel.isLoading) {
                    await viewModel.loadFirstContactsPage()
                }
            }
        }
        .listStyle(.plain)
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
        }
        .task(id: reloadID) {
            await viewModel.loadFirstContactsPage()
        }
        .refreshable { await viewModel.loadFirstContactsPage() }
    }
}
