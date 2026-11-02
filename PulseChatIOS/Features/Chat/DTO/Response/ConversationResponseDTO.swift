nonisolated struct ConversationResponseDTO: Decodable, Identifiable, Equatable {
    let id: String
    let otherUsername: String?
    let otherFirstName: String?
    let otherLastName: String?
    let title: String?
    let otherAvatarUrl: String?
    let lastMessage: MessageResponseDTO?
    let unreadCount: Int
}
