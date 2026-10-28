import SwiftUI
import Foundation

struct ProfileAvatarView: View {
    let urlString: String?

    private var url: URL? {
        urlString.flatMap { URL(string: $0) }
    }

    private var placeholder: some View {
        Image(systemName: ProfileAvatarLayout.placeholderSymbol)
            .resizable()
            .scaledToFit()
            .foregroundStyle(.secondary)
    }

    var body: some View {
        Group {
            if let url {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFill()
                    } else if phase.error != nil {
                        placeholder
                    } else {
                        ProgressView()
                    }
                }
            } else {
                placeholder
            }
        }
        .frame(width: ProfileAvatarLayout.size, height: ProfileAvatarLayout.size)
        .clipShape(Circle())
        .accessibilityHidden(true)
    }
}
