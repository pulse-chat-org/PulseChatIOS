import Foundation

@MainActor
struct AuthService {
    private let client: APIClient
    private let baseURL: URL

    init(client: APIClient? = nil, baseURL: URL? = nil) {
        self.client = client ?? APIClient()
        self.baseURL = baseURL ?? AppConfiguration.apiBaseURL
    }


    func login(
        username: String,
        password: String
    ) async throws -> LoginResponseDTO {
        let body = LoginRequestDTO(
            username: username.trimmingCharacters(in: .whitespacesAndNewlines),
            password: password
        )
        
        let request = client.makeRequest(
            baseURL: baseURL,
            path: APIEndpoints.Auth.login,
            method: .post,
            contentType: HTTPContentType.json,
            body: try JSONEncoder().encode(body)
        )
        return try await client.sendJSON(request, as: LoginResponseDTO.self)
    }
    
    func currentUser(idToken: String) async throws -> AuthUserDTO {
        let request = client.makeRequest(
            baseURL: baseURL,
            path: APIEndpoints.Users.me,
            method: .get,
            idToken: idToken
        )
        return try await client.sendJSON(request, as: AuthUserDTO.self)
    }
    
    func refresh(refreshToken: String) async throws -> TokenRefreshResponseDTO {
        let request = client.makeRequest(
            baseURL: baseURL,
            path: APIEndpoints.Auth.refresh,
            method: .post,
            contentType: HTTPContentType.json,
            body: try JSONEncoder().encode(
                TokenRefreshRequestDTO(refreshToken: refreshToken)
            )
        )
        return try await client.sendJSON(request, as: TokenRefreshResponseDTO.self)
    }
    
    func registerAccount(
        request body: RegisterRequestDTO
    ) async throws -> AuthUserDTO {
        let request = client.makeRequest(
            baseURL: baseURL,
            path: APIEndpoints.Auth.register,
            method: .post,
            contentType: HTTPContentType.json,
            body: try JSONEncoder().encode(body)
        )
        let response = try await client.sendJSON(request, as: RegisterResponseDTO.self)
        return response.user
    }
}
