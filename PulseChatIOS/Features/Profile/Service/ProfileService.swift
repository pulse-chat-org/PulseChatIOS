import Foundation

@MainActor
struct ProfileService {
    private let client: APIClient
    private let baseURL: URL

    init(client: APIClient? = nil, baseURL: URL? = nil) {
        self.client = client ?? APIClient()
        self.baseURL = baseURL ?? AppConfiguration.apiBaseURL
    }

    func fetchCurrentProfile(
        idToken: String
    ) async throws -> ProfileResponseDTO {
        let url = baseURL.appending(path: APIEndpoints.Users.me)
        var request = URLRequest(url: url)
        request.httpMethod = HTTPMethod.get.rawValue
        request.setValue(
            "\(HTTPAuthorizationScheme.bearer) \(idToken)",
            forHTTPHeaderField: HTTPHeader.authorization
        )

        let data = try await client.send(request)
        return try JSONDecoder().decode(
            ProfileResponseDTO.self,
            from: data
        )
    }
    
    func updateCurrentProfile(
        request body: ProfileUpdateRequestDTO,
        idToken: String
    ) async throws -> ProfileResponseDTO {
        let multipart = MultipartFormData(textFields: [
            (name: ProfileAPIField.firstName, value: body.firstName),
            (name: ProfileAPIField.lastName, value: body.lastName),
            (name: ProfileAPIField.phoneNumber, value: body.phoneNumber)
        ])

        return try await sendProfileUpdate(
            multipart: multipart,
            idToken: idToken
        )
    }
    
    func uploadCurrentAvatar(
        jpegData: Data,
        idToken: String
    ) async throws -> ProfileResponseDTO {
        let file = MultipartFile(
            fieldName: ProfileAPIField.avatar,
            fileName: AvatarImagePolicy.uploadFileName,
            contentType: HTTPContentType.jpeg,
            data: jpegData
        )
        let multipart = MultipartFormData(
            textFields: [],
            files: [file]
        )
        return try await sendProfileUpdate(
            multipart: multipart,
            idToken: idToken
        )
    }
    
    private func sendProfileUpdate(
        multipart: MultipartFormData,
        idToken: String
    ) async throws -> ProfileResponseDTO {
        let url = baseURL.appending(path: APIEndpoints.Users.me)
        var request = URLRequest(url: url)
        request.httpMethod = HTTPMethod.patch.rawValue
        request.setValue(
            multipart.contentType,
            forHTTPHeaderField: HTTPHeader.contentType
        )
        request.setValue(
            "\(HTTPAuthorizationScheme.bearer) \(idToken)",
            forHTTPHeaderField: HTTPHeader.authorization
        )
        request.httpBody = multipart.body

        let data = try await client.send(request)
        return try JSONDecoder().decode(ProfileResponseDTO.self, from: data)
    }
    
    func fetchPublicProfile(
        userID: String,
        idToken: String
    ) async throws -> PublicUserProfileResponseDTO {
        let url = baseURL.appending(
            path: APIEndpoints.Users.publicProfile(userID: userID)
        )
        var request = URLRequest(url: url)
        request.httpMethod = HTTPMethod.get.rawValue
        request.setValue(
            "\(HTTPAuthorizationScheme.bearer) \(idToken)",
            forHTTPHeaderField: HTTPHeader.authorization
        )

        let data = try await client.send(request)
        return try JSONDecoder().decode(
            PublicUserProfileResponseDTO.self,
            from: data
        )
    }
}
