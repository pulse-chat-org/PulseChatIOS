import SwiftUI

struct PersonRowView: View {
    let displayName: String
    let username: String
    let avatarURL: String?

    var body: some View {
        HStack(spacing: AppLayout.medium) {
            AvatarView(urlString: avatarURL, size: AvatarLayout.row)
            VStack(alignment: .leading, spacing: ContactRowLayout.textSpacing) {
                Text(displayName).font(.headline).lineLimit(2)
                if displayName != username {
                    Text(username).font(.subheadline)
                        .foregroundStyle(Color(.textSecondary)).lineLimit(2)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
