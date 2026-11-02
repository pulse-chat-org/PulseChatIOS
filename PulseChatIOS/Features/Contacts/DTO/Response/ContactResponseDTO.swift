nonisolated struct ContactResponseDTO: Decodable, Identifiable, Equatable {
    let id: String
    let contactUserId: String
    let username: String
    let firstName: String?
    let lastName: String?
    let avatarUrl: String?
    let alias: String?
    let online: Bool
}
