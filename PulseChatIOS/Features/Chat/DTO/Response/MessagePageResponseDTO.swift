nonisolated struct MessagePageResponseDTO: Decodable {
    let items: [MessageResponseDTO]
    let nextCursor: String?
    let hasMore: Bool
    let previousCursor: String?
    let hasNewer: Bool
}
