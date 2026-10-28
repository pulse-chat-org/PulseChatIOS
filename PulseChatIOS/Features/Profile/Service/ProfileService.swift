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
        let request = client.makeRequest(
            baseURL: baseURL,
            path: APIEndpoints.Users.me,
            method: .get,
            idToken: idToken
        )
        return try await client.sendJSON(request, as: ProfileResponseDTO.self)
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
        let request = client.makeRequest(
            baseURL: baseURL,
            path: APIEndpoints.Users.me,
            method: .patch,
            idToken: idToken,
            contentType: multipart.contentType,
            body: multipart.body
        )
        return try await client.sendJSON(request, as: ProfileResponseDTO.self)
    }
    
    func fetchPublicProfile(
        userID: String,
        idToken: String
    ) async throws -> PublicUserProfileResponseDTO {
        let request = client.makeRequest(
            baseURL: baseURL,
            path: APIEndpoints.Users.publicProfile(userID: userID),
            method: .get,
            idToken: idToken
        )
        return try await client.sendJSON(request, as: PublicUserProfileResponseDTO.self)

    }
}
