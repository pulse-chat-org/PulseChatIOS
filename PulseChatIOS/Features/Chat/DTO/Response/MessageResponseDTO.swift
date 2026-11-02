nonisolated struct MessageResponseDTO: Decodable, Identifiable, Equatable {
    let id: String
    let conversationId: String
    let content: String?
    let messageType: String
    let status: String
    let sentByCurrentUser: Bool
}
