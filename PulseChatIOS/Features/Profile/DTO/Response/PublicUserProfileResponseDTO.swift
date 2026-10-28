nonisolated struct PublicUserProfileResponseDTO: Decodable {
    let id: String
    let username: String
    let firstName: String?
    let lastName: String?
    let avatarUrl: String?
    let online: Bool
}
