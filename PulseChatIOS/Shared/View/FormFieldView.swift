import SwiftUI

struct FormFieldView<Content: View>: View {
    let title: String
    private let content: Content
    @ScaledMetric(relativeTo: .body) private var minHeight = AppLayout.controlHeight

    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppLayout.small) {
            Text(title).font(.caption).foregroundStyle(Color(.textSecondary))
            content
                .textFieldStyle(.plain)
                .padding(.horizontal, AppLayout.medium)
                .frame(minHeight: minHeight)
                .background(Color(.surfaceMuted))
                .clipShape(RoundedRectangle(cornerRadius: AppLayout.cornerRadius))
        }
    }
}
