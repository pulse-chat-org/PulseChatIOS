import Foundation

struct AuthService {
    private let client: APIClient
    private let baseURL: URL

    init(
        client: APIClient = APIClient(),
        baseURL: URL = AppConfiguration.apiBaseURL
    ) {
        self.client = client
        self.baseURL = baseURL
    }

    func login(
        username: String,
        password: String
    ) async throws -> LoginResponseDTO {
        let body = LoginRequestDTO(
            username: username.trimmingCharacters(in: .whitespacesAndNewlines),
            password: password
        )

        let url = baseURL.appending(path: APIEndpoints.Auth.login)
        var request = URLRequest(url: url)
        request.httpMethod = HTTPMethod.post.rawValue
        request.setValue(
            HTTPContentType.json,
            forHTTPHeaderField: HTTPHeader.contentType
        )
        request.httpBody = try JSONEncoder().encode(body)

        let data = try await client.send(request)
        return try JSONDecoder().decode(LoginResponseDTO.self, from: data)
    }
    
    func currentUser(idToken: String) async throws -> AuthUserDTO {
        let url = baseURL.appending(path: APIEndpoints.Users.me)
        var request = URLRequest(url: url)
        request.httpMethod = HTTPMethod.get.rawValue
        request.setValue(
            "\(HTTPAuthorizationScheme.bearer) \(idToken)",
            forHTTPHeaderField: HTTPHeader.authorization
        )

        let data = try await client.send(request)
        return try JSONDecoder().decode(AuthUserDTO.self, from: data)
    }
    
    func refresh(refreshToken: String) async throws -> TokenRefreshResponseDTO {
        let url = baseURL.appending(path: APIEndpoints.Auth.refresh)
        var request = URLRequest(url: url)
        request.httpMethod = HTTPMethod.post.rawValue
        request.setValue(
            HTTPContentType.json,
            forHTTPHeaderField: HTTPHeader.contentType
        )
        request.httpBody = try JSONEncoder().encode(
            TokenRefreshRequestDTO(refreshToken: refreshToken)
        )

        let data = try await client.send(request)
        return try JSONDecoder().decode(
            TokenRefreshResponseDTO.self,
            from: data
        )
    }
    
    func registerAccount(
        request body: RegisterRequestDTO
    ) async throws -> AuthUserDTO {
        let url = baseURL.appending(path: APIEndpoints.Auth.register)
        var request = URLRequest(url: url)
        request.httpMethod = HTTPMethod.post.rawValue
        request.setValue(
            HTTPContentType.json,
            forHTTPHeaderField: HTTPHeader.contentType
        )
        request.httpBody = try JSONEncoder().encode(body)

        let data = try await client.send(request)
        let response = try JSONDecoder().decode(
            RegisterResponseDTO.self,
            from: data
        )
        return response.user
    }
}
