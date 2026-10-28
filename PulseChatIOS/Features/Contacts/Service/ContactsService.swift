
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
        let request = client.makeRequest(
            baseURL: baseURL,
            path: APIEndpoints.Contacts.collection,
            method: .get,
            idToken: idToken
        )
        return try await client.sendJSON(request, as: CursorPageResponseDTO<ContactResponseDTO>.self)

    }
    
    func fetchContactRecommendations(
        idToken: String
    ) async throws -> [ContactRecommendationResponseDTO] {
        let request = client.makeRequest(
            baseURL: baseURL,
            path: APIEndpoints.Contacts.recommendations,
            method: .get,
            idToken: idToken
        )
        return try await client.sendJSON(request, as: [ContactRecommendationResponseDTO].self)

    }
    
    func createContact(
        userID: String,
        idToken: String
    ) async throws -> [ContactResponseDTO] {
        let request = client.makeRequest(
            baseURL: baseURL,
            path: APIEndpoints.Contacts.collection,
            method: .post,
            idToken: idToken,
            contentType: HTTPContentType.json,
            body: try JSONEncoder().encode(
                ContactCreateRequestDTO(userIDs: [userID])
            )
        )
        return try await client.sendJSON(request, as: [ContactResponseDTO].self)
    }
    
    func fetchContactRelationship(
        userID: String,
        idToken: String
    ) async throws -> ContactRelationshipResponseDTO {        
        let request = client.makeRequest(
            baseURL: baseURL,
            path: APIEndpoints.Contacts.relationship(userID: userID),
            method: .get,
            idToken: idToken
        )
        return try await client.sendJSON(request, as: ContactRelationshipResponseDTO.self)

    }
    
    func deleteContact(
        contactID: String,
        idToken: String
    ) async throws {
        let request = client.makeRequest(
            baseURL: baseURL,
            path: APIEndpoints.Contacts.detail(contactID: contactID),
            method: .delete,
            idToken: idToken
        )
        _ = try await client.send(request)
    }
}
