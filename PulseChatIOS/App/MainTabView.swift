
import SwiftUI

struct MainTabView: View {
    @Environment(AppSession.self) private var session

    var body: some View {
        TabView {
            Tab(
                AppText.Contacts.title,
                systemImage: AppTabSymbols.contacts
            ) {
                NavigationStack {
                    ContactsView(
                        requestExecutor: session.authenticatedRequestExecutor
                    )
                }
            }

            Tab(
                AppText.Profile.title,
                systemImage: AppTabSymbols.profile
            ) {
                NavigationStack {
                    ProfileView(
                        requestExecutor: session.authenticatedRequestExecutor
                    )
                }
            }
        }
        .tint(Color(.brandPrimary))
    }
}
