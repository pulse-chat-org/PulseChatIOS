import SwiftUI

struct PrimaryActionButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @ScaledMetric(relativeTo: .body) private var minHeight = AppLayout.controlHeight

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(isEnabled ? Color(.onPrimary) : Color(.textSecondary))
            .padding(.horizontal, AppLayout.medium)
            .padding(.vertical, AppLayout.small)
            .frame(maxWidth: .infinity, minHeight: minHeight)
            .background {
                RoundedRectangle(cornerRadius: AppLayout.cornerRadius)
                    .fill(isEnabled
                        ? (configuration.isPressed ? Color(.textSecondary) : Color(.brandPrimary))
                        : Color(.surfaceMuted))
            }
    }
}

struct SecondaryActionButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @ScaledMetric(relativeTo: .body) private var minHeight = AppLayout.controlHeight

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(isEnabled ? Color(.brandPrimary) : Color(.textSecondary))
            .padding(.horizontal, AppLayout.medium)
            .padding(.vertical, AppLayout.small)
            .frame(maxWidth: .infinity, minHeight: minHeight)
            .background {
                RoundedRectangle(cornerRadius: AppLayout.cornerRadius)
                    .fill(configuration.isPressed ? Color(.surfaceMuted) : Color(.appBackground))
            }
            .overlay {
                RoundedRectangle(cornerRadius: AppLayout.cornerRadius)
                    .stroke(Color(.appBorder), lineWidth: AppLayout.borderWidth)
            }
    }
}
