import SwiftUI

struct ProfileHeaderView<Actions: View>: View {
    let username: String
    let firstName: String?
    let lastName: String?
    let avatarURL: String?
    private let actions: Actions

    init(
        username: String,
        firstName: String?,
        lastName: String?,
        avatarURL: String?,
        @ViewBuilder actions: () -> Actions = { EmptyView() }
    ) {
        self.username = username
        self.firstName = firstName
        self.lastName = lastName
        self.avatarURL = avatarURL
        self.actions = actions()
    }

    private var displayName: String {
        PersonNameFormatter.displayName(
            username: username, firstName: firstName, lastName: lastName
        )
    }

    var body: some View {
        VStack(spacing: AppLayout.medium) {
            AvatarView(urlString: avatarURL)
            Text(displayName).font(.title2.weight(.semibold))
                .multilineTextAlignment(.center)
            if displayName != username {
                Text(username).font(.subheadline).foregroundStyle(Color(.textSecondary))
            }
            actions
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppLayout.large)
    }
}
