nonisolated struct CursorPageResponseDTO<Item: Decodable>: Decodable {
    let items: [Item]
    let nextCursor: String?
    let hasMore: Bool
    let previousCursor: String?
    let hasPrevious: Bool
}
