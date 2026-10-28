struct RegisterRequestDTO: Encodable {
    let username: String
    let email: String
    let password: String
    let firstName: String
    let lastName: String
}
