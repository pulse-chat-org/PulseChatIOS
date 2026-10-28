//
//  WelcomeView.swift
//  PulseChatIOS
//
//  Created by Truc Huynh Anh Nguyen on 19/10/26.
//
import SwiftUI

struct WelcomeView: View {
    let appName = "Pulse Chat"
    @Environment(AppSession.self) private var session

    var body: some View {
        VStack(spacing: WelcomeLayout.spacing) {
            Image(.pulseChatLogo)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(
                    width: WelcomeLayout.logoSize,
                    height: WelcomeLayout.logoSize
                )
                .accessibilityHidden(true)

            Text(appName)
                .font(.largeTitle)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
        }
        .padding(WelcomeLayout.contentPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .foregroundStyle(.primary)
        .background(Color(.appBackground))
        .safeAreaInset(edge: .bottom, spacing: .zero) {
            VStack(spacing: WelcomeLayout.spacing) {
                NavigationLink {
                    LoginView(session: session)
                } label: {
                    Text(AppText.Welcome.loginAction)
                        .foregroundStyle(Color(.onPrimary))
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .tint(Color(.brandPrimary))

                NavigationLink(AppText.Welcome.registerAction) {
                    RegisterView()
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                .tint(Color(.brandPrimary))
            }
            .padding(WelcomeLayout.contentPadding)
            .background(Color(.appBackground))
        }
    }
}

#Preview {
    NavigationStack {
        WelcomeView()
    }
    .environment(AppSession())
}
