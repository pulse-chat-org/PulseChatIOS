import SwiftUI
import Foundation

struct AppRootView: View {
    @Environment(AppSession.self) private var session
    @State private var restoreID = UUID()
    @State private var isRetryingRestore = false

    var body: some View {
        Group {
            switch session.state {
            case .restoring:
                if isRetryingRestore {
                    restoreFailureContent
                } else {
                    SessionLoadingView()
                }
            case .signedOut:
                NavigationStack { WelcomeView() }
            case .signedIn(let user):
                MainTabView()
                    .id(user.id)
            case .failed:
                restoreFailureContent
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .appScreen()
        .task(id: restoreID) {
            defer { isRetryingRestore = false }
            await session.restore()
        }
    }

    private var restoreFailureContent: some View {
        VStack(spacing: AppLayout.medium) {
            InlineErrorView(message: AppText.Session.restoreFailed)
            Button {
                isRetryingRestore = true
                restoreID = UUID()
            } label: {
                ActionLoadingLabel(isLoading: isRetryingRestore, title: AppText.Actions.retry) {
                    Text(AppText.Actions.retry)
                }
            }
            .buttonStyle(SecondaryActionButtonStyle())
            .disabled(isRetryingRestore)
        }
        .frame(maxWidth: AppLayout.formMaxWidth)
        .padding(AppLayout.large)
    }
}
