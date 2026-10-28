nonisolated struct ContactResponseDTO: Decodable, Identifiable {
    let id: String
    let contactUserId: String
    let username: String
    let firstName: String?
    let lastName: String?
    let avatarUrl: String?
    let alias: String?
    let online: Bool
}
