struct LoginResponseDTO: Decodable {
    let idToken: String
    let refreshToken: String
    let expiresIn: String
    let user: AuthUserDTO
}
