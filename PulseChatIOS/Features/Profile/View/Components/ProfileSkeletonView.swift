import SwiftUI

struct ProfileSkeletonView: View {
    var showsPrivateFields = true

    var body: some View {
        Section {
            VStack(spacing: AppLayout.medium) {
                Circle()
                    .fill(Color(.surfaceMuted))
                    .frame(width: AvatarLayout.profile, height: AvatarLayout.profile)
                SkeletonBlockView(
                    width: LoadingLayout.titleWidth,
                    height: LoadingLayout.titleHeight
                )
                SkeletonBlockView(
                    width: LoadingLayout.subtitleWidth,
                    height: LoadingLayout.subtitleHeight
                )
                if showsPrivateFields {
                    SkeletonBlockView(height: AppLayout.controlHeight)
                        .frame(maxWidth: AppLayout.formMaxWidth)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, AppLayout.large)
            .listRowSeparator(.hidden)
        }
        .accessibilityHidden(true)
        Section(AppText.Profile.accountSection) {
            field(AppText.Account.username)
            if showsPrivateFields { field(AppText.Account.email) }
        }
        .accessibilityHidden(true)
        Section(AppText.Profile.personalSection) {
            field(AppText.Account.firstName)
            field(AppText.Account.lastName)
            if showsPrivateFields { field(AppText.Account.phoneNumber) }
        }
        .accessibilityHidden(true)
    }

    // Show where a user's field will appear without presenting invented profile data.
    private func field(_ title: String) -> some View {
        LabeledContent(title) {
            SkeletonBlockView(
                width: LoadingLayout.valueWidth,
                height: LoadingLayout.subtitleHeight
            )
        }
    }
}
