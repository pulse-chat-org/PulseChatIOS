import SwiftUI
import Foundation

struct AppRootView: View {
    @Environment(AppSession.self) private var session
    @State private var restoreID = UUID()

    var body: some View {
        Group {
            switch session.state {
            case .restoring:
                ProgressView()
            case .signedOut:
                NavigationStack { WelcomeView() }
            case .signedIn(let user):
                MainTabView()
                    .id(user.id)
            case .failed:
                VStack {
                    InlineErrorView(message: AppText.Session.restoreFailed)
                    Button(AppText.Actions.retry) { restoreID = UUID() }
                }
            }
        }
        .task(id: restoreID) {
            await session.restore()
        }
    }
}
