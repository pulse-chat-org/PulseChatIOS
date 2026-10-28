import SwiftUI
import Foundation

struct AvatarView: View {
    let urlString: String?
    private let size: CGFloat

    init(urlString: String?, size: CGFloat? = nil) {
        self.urlString = urlString
        self.size = size ?? AvatarLayout.profile
    }

    private var placeholder: some View {
        Image(systemName: AvatarLayout.placeholderSymbol)
            .resizable()
            .scaledToFit()
            .foregroundStyle(.secondary)
    }

    var body: some View {
        Group {
            if let url = urlString.flatMap({ URL(string: $0) }) {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFill()
                    } else if phase.error != nil {
                        placeholder
                    } else {
                        Circle().fill(Color(.surfaceMuted))
                    }
                }
            } else {
                placeholder
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .accessibilityHidden(true)
    }
}
