nonisolated struct ContactRecommendationResponseDTO: Decodable, Identifiable {
    let userId: String
    let username: String
    let firstName: String?
    let lastName: String?
    let avatarUrl: String?
    let online: Bool

    var id: String { userId }
}
