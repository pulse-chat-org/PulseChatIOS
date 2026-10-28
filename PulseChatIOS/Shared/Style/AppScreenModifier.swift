import SwiftUI

struct AppScreenModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .scrollContentBackground(.hidden)
            .background(Color(.appBackground))
            .foregroundStyle(.primary)
            .tint(Color(.brandPrimary))
    }
}

extension View {
    func appScreen() -> some View {
        modifier(AppScreenModifier())
    }
}
