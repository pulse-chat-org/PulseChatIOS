import SwiftUI

struct ActionLoadingLabel<Content: View>: View {
    let isLoading: Bool
    let title: String
    var spinnerTint: Color? = nil
    @ViewBuilder let content: () -> Content

    var body: some View {
        // An overlay cannot resize the action when its text is replaced.
        content()
            .opacity(isLoading ? 0 : 1)
            .overlay {
                if isLoading {
                    ProgressView().tint(spinnerTint ?? Color(.brandPrimary))
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(title)
            .accessibilityValue(isLoading ? AppText.Loading.inProgress : "")
    }
}
