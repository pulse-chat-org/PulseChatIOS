import SwiftUI

struct SkeletonBlockView: View {
    var width: CGFloat? = nil
    let height: CGFloat

    var body: some View {
        RoundedRectangle(cornerRadius: AppLayout.cornerRadius)
            .fill(Color(.surfaceMuted))
            .frame(width: width, height: height)
            .accessibilityHidden(true)
    }
}

struct SkeletonPersonRowView: View {
    var showsAction = false

    var body: some View {
        HStack(spacing: AppLayout.medium) {
            Circle()
                .fill(Color(.surfaceMuted))
                .frame(width: AvatarLayout.row, height: AvatarLayout.row)
            VStack(alignment: .leading, spacing: ContactRowLayout.textSpacing) {
                SkeletonBlockView(
                    width: LoadingLayout.titleWidth,
                    height: LoadingLayout.titleHeight
                )
                SkeletonBlockView(
                    width: LoadingLayout.subtitleWidth,
                    height: LoadingLayout.subtitleHeight
                )
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if showsAction {
                SkeletonBlockView(width: AppLayout.tapTarget, height: AppLayout.tapTarget)
            }
        }
        .personListRow()
        .accessibilityHidden(true)
    }
}

struct SkeletonPersonListView: View {
    var showsAction = false

    var body: some View {
        ForEach(0..<LoadingLayout.placeholderRowCount, id: \.self) { _ in
            SkeletonPersonRowView(showsAction: showsAction)
        }
    }
}

