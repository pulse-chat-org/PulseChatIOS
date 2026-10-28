import SwiftUI

struct SessionLoadingView: View {
    var body: some View {
        Image(.pulseChatLogo)
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .frame(width: AppLayout.logoSize, height: AppLayout.logoSize)
            .accessibilityLabel(AppText.Loading.inProgress)
    }
}
