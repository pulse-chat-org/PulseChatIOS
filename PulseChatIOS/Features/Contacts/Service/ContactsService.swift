
import Foundation

@MainActor
struct ContactsService {
    private let client: APIClient
    private let baseURL: URL

    init(client: APIClient? = nil, baseURL: URL? = nil) {
        self.client = client ?? APIClient()
        self.baseURL = baseURL ?? AppConfiguration.apiBaseURL
    }

    func fetchFirstContactsPage(
        idToken: String
    ) async throws -> CursorPageResponseDTO<ContactResponseDTO> {
        let url = baseURL.appending(path: APIEndpoints.Contacts.collection)
        var request = URLRequest(url: url)
        request.httpMethod = HTTPMethod.get.rawValue
        request.setValue(
            "\(HTTPAuthorizationScheme.bearer) \(idToken)",
            forHTTPHeaderField: HTTPHeader.authorization
        )
        let data = try await client.send(request)
        return try JSONDecoder().decode(
            CursorPageResponseDTO<ContactResponseDTO>.self, from: data
        )
    }
    
    func fetchContactRecommendations(
        idToken: String
    ) async throws -> [ContactRecommendationResponseDTO] {
        let url = baseURL.appending(
            path: APIEndpoints.Contacts.recommendations
        )
        var request = URLRequest(url: url)
        request.httpMethod = HTTPMethod.get.rawValue
        request.setValue(
            "\(HTTPAuthorizationScheme.bearer) \(idToken)",
            forHTTPHeaderField: HTTPHeader.authorization
        )

        let data = try await client.send(request)
        return try JSONDecoder().decode(
            [ContactRecommendationResponseDTO].self,
            from: data
        )
    }
    
    func createContact(
        userID: String,
        idToken: String
    ) async throws -> [ContactResponseDTO] {
        let url = baseURL.appending(path: APIEndpoints.Contacts.collection)
        var request = URLRequest(url: url)
        request.httpMethod = HTTPMethod.post.rawValue
        request.setValue(
            HTTPContentType.json,
            forHTTPHeaderField: HTTPHeader.contentType
        )
        request.setValue(
            "\(HTTPAuthorizationScheme.bearer) \(idToken)",
            forHTTPHeaderField: HTTPHeader.authorization
        )
        request.httpBody = try JSONEncoder().encode(
            ContactCreateRequestDTO(userIDs: [userID])
        )

        let data = try await client.send(request)
        return try JSONDecoder().decode(
            [ContactResponseDTO].self,
            from: data
        )
    }
    
    func fetchContactRelationship(
        userID: String,
        idToken: String
    ) async throws -> ContactRelationshipResponseDTO {
        let url = baseURL.appending(
            path: APIEndpoints.Contacts.relationship(userID: userID)
        )
        var request = URLRequest(url: url)
        request.httpMethod = HTTPMethod.get.rawValue
        request.setValue(
            "\(HTTPAuthorizationScheme.bearer) \(idToken)",
            forHTTPHeaderField: HTTPHeader.authorization
        )

        let data = try await client.send(request)
        return try JSONDecoder().decode(
            ContactRelationshipResponseDTO.self,
            from: data
        )
    }
    
    func deleteContact(
        contactID: String,
        idToken: String
    ) async throws {
        let url = baseURL.appending(
            path: APIEndpoints.Contacts.detail(contactID: contactID)
        )
        var request = URLRequest(url: url)
        request.httpMethod = HTTPMethod.delete.rawValue
        request.setValue(
            "\(HTTPAuthorizationScheme.bearer) \(idToken)",
            forHTTPHeaderField: HTTPHeader.authorization
        )

        _ = try await client.send(request)
    }
}
