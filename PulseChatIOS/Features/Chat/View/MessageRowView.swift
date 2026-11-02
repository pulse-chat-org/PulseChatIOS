
import SwiftUI

struct MessageRowView: View {
    let message: MessageResponseDTO

    private var displayText: String {
        if message.status == MessageAPIValues.Status.deleted {
            return AppText.Chat.deletedMessage
        }
        guard message.messageType == MessageAPIValues.MessageType.text else {
            return AppText.Chat.unsupportedMessage
        }
        return message.content ?? AppText.Chat.unsupportedMessage
    }

    var body: some View {
        Text(displayText)
            .foregroundStyle(message.sentByCurrentUser ? Color(.onPrimary) : Color(.brandPrimary))
            .padding(.horizontal, AppLayout.medium)
            .padding(.vertical, AppLayout.small)
            .background {
                RoundedRectangle(cornerRadius: AppLayout.cornerRadius)
                    .fill(message.sentByCurrentUser ? Color(.brandPrimary) : Color(.surfaceMuted))
            }
            .frame(
                maxWidth: ChatLayout.maximumBubbleWidth,
                alignment: message.sentByCurrentUser ? .trailing : .leading
            )
            .frame(
                maxWidth: .infinity,
                alignment: message.sentByCurrentUser ? .trailing : .leading
            )
    }
}
