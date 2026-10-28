import SwiftUI

struct ProfileHeaderView: View {
    let username: String
    let firstName: String?
    let lastName: String?
    let avatarURL: String?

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
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppLayout.large)
    }
}
