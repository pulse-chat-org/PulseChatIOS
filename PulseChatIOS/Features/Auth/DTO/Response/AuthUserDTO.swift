struct AuthUserDTO: Decodable {
    let id: String
    let username: String
    let email: String
    let firstName: String?
    let lastName: String?
}
