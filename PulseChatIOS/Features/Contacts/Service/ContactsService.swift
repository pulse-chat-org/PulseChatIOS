
import Foundation

@MainActor
struct ContactsService {
    private let client: APIClient
    private let baseURL: URL

    init(client: APIClient? = nil, baseURL: URL? = nil) {
        self.client = client ?? APIClient()
        self.baseURL = baseURL ?? AppConfiguration.apiBaseURL
    }
   
    func fetchContactsPage(
        cursor: String?,
        idToken: String,
        newer: Bool = false,
        pageSize: Int = PaginationConstants.pageSize
    ) async throws -> CursorPageResponseDTO<ContactResponseDTO> {
        var queryItems = [
            URLQueryItem(
                name: HTTPQueryKey.size,
                value: String(pageSize)
            ),
            URLQueryItem(name: HTTPQueryKey.newer, value: String(newer))
        ]
        if let cursor {
            queryItems.append(URLQueryItem(name: HTTPQueryKey.cursor, value: cursor))
        }
        let request = client.makeRequest(
            baseURL: baseURL,
            path: APIEndpoints.Contacts.collection,
            method: .get,
            idToken: idToken,
            queryItems: queryItems
        )
        return try await client.sendJSON(
            request,
            as: CursorPageResponseDTO<ContactResponseDTO>.self
        )
    }


    func searchContacts(
        query: String,
        page: Int,
        idToken: String,
        pageSize: Int = PaginationConstants.pageSize
    ) async throws -> SearchPageResponseDTO<ContactResponseDTO> {
        let queryItems = [
            URLQueryItem(name: HTTPQueryKey.query, value: query),
            URLQueryItem(name: HTTPQueryKey.page, value: String(page)),
            URLQueryItem(
                name: HTTPQueryKey.size,
                value: String(pageSize)
            )
        ]
        let request = client.makeRequest(
            baseURL: baseURL,
            path: APIEndpoints.Contacts.search,
            method: .get,
            idToken: idToken,
            queryItems: queryItems
        )
        return try await client.sendJSON(
            request,
            as: SearchPageResponseDTO<ContactResponseDTO>.self
        )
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
