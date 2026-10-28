import SwiftUI

struct RetryActionView: View {
    let error: String?
    var isDisabled = false
    let action: @MainActor () async -> Void
    @State private var retryTask: Task<Void, Never>?

    var body: some View {
        if error != nil || retryTask != nil {
            if let error { InlineErrorView(message: error) }
            Button {
                // A retry stays visible even when the request clears its previous error.
                guard retryTask == nil else { return }
                retryTask = Task {
                    defer { retryTask = nil }
                    await action()
                }
            } label: {
                ActionLoadingLabel(
                    isLoading: retryTask != nil,
                    title: AppText.Actions.retry
                ) {
                    Text(AppText.Actions.retry)
                }
            }
            .disabled(isDisabled || retryTask != nil)
            .onDisappear { retryTask?.cancel() }
        }
    }
}
