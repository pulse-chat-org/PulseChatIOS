import SwiftUI

struct PersonListRowModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .listRowInsets(EdgeInsets(
                top: ContactRowLayout.verticalInset,
                leading: ContactRowLayout.horizontalInset,
                bottom: ContactRowLayout.verticalInset,
                trailing: ContactRowLayout.horizontalInset
            ))
            .alignmentGuide(.listRowSeparatorLeading) { _ in
                -ContactRowLayout.horizontalInset
            }
            .alignmentGuide(.listRowSeparatorTrailing) { dimensions in
                dimensions.width + ContactRowLayout.horizontalInset
            }
            .listRowSeparatorTint(Color(.appBorder))
    }
}

extension View {
    func personListRow() -> some View {
        modifier(PersonListRowModifier())
    }
}
