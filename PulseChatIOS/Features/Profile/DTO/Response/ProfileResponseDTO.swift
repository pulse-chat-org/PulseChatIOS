struct ProfileResponseDTO: Decodable {
    let id: String
    let username: String
    let email: String
    let firstName: String?
    let lastName: String?
    let phoneNumber: String?
    let avatarUrl: String?
}
