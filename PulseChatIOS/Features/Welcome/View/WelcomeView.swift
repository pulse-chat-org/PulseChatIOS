//
//  WelcomeView.swift
//  PulseChatIOS
//
//  Created by Truc Huynh Anh Nguyen on 19/10/26.
//
import SwiftUI

struct WelcomeView: View {
    @Environment(AppSession.self) private var session

    var body: some View {
        VStack(spacing: AppLayout.large) {
            Image(.pulseChatLogo)
                .renderingMode(.template)
                .resizable().scaledToFit()
                .frame(width: AppLayout.logoSize, height: AppLayout.logoSize)
                .foregroundStyle(Color(.brandPrimary))
                .accessibilityHidden(true)
            Text(AppText.Brand.appName)
                .font(.largeTitle.weight(.bold))
                .multilineTextAlignment(.center)
        }
        .padding(AppLayout.large)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .appScreen()
        .safeAreaInset(edge: .bottom, spacing: .zero) {
            VStack(spacing: AppLayout.medium) {
                NavigationLink { LoginView(session: session) } label: {
                    Text(AppText.Welcome.loginAction)
                }
                .buttonStyle(PrimaryActionButtonStyle())
                NavigationLink { RegisterView() } label: {
                    Text(AppText.Welcome.registerAction)
                }
                .buttonStyle(SecondaryActionButtonStyle())
            }
            .frame(maxWidth: AppLayout.formMaxWidth)
            .padding(AppLayout.large)
            .frame(maxWidth: .infinity)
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
