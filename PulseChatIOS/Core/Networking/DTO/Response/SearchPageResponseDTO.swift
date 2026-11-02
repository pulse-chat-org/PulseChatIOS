nonisolated struct SearchPageResponseDTO<Item: Decodable>: Decodable {
    let items: [Item]
    let nextPage: Int?
    let hasMore: Bool
}
