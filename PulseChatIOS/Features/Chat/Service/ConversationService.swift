
import Foundation

@MainActor
struct ConversationService {
    private let client: APIClient
    private let baseURL: URL

    init(client: APIClient? = nil, baseURL: URL? = nil) {
        self.client = client ?? APIClient()
        self.baseURL = baseURL ?? AppConfiguration.apiBaseURL
    }

    func getOrCreateDirectConversation(
        contactID: String,
        idToken: String
    ) async throws -> ConversationResponseDTO {
        let request = client.makeRequest(
            baseURL: baseURL,
            path: APIEndpoints.Conversations.direct(contactID: contactID),
            method: .post,
            idToken: idToken
        )
        return try await client.sendJSON(request, as: ConversationResponseDTO.self)
    }
    
    func fetchMessageHistoryPage(
        conversationID: String,
        cursor: String?,
        direction: MessageHistoryDirection = .older,
        idToken: String,
        pageSize: Int = MessageHistoryConstants.pageSize
    ) async throws -> MessagePageResponseDTO {
        var queryItems = [
            URLQueryItem(
                name: HTTPQueryKey.size,
                value: String(pageSize)
            ),
            URLQueryItem(
                name: HTTPQueryKey.newer,
                value: String(direction.requestsNewer)
            )
        ]
        if let cursor {
            queryItems.append(URLQueryItem(name: HTTPQueryKey.cursor, value: cursor))
        }
        let request = client.makeRequest(
            baseURL: baseURL,
            path: APIEndpoints.Conversations.messages(conversationID: conversationID),
            method: .get,
            idToken: idToken,
            queryItems: queryItems
        )
        return try await client.sendJSON(request, as: MessagePageResponseDTO.self)
    }

    // When the user opens or scrolls the inbox, load one page of conversations.
    func fetchConversationsPage(
        cursor: String?,
        idToken: String,
        pageSize: Int = PaginationConstants.pageSize
    ) async throws -> CursorPageResponseDTO<ConversationResponseDTO> {
        var queryItems = [
            URLQueryItem(name: HTTPQueryKey.size, value: String(pageSize))
        ]
        if let cursor {
            queryItems.append(URLQueryItem(name: HTTPQueryKey.cursor, value: cursor))
        }

        let request = client.makeRequest(
            baseURL: baseURL,
            path: APIEndpoints.Conversations.collection,
            method: .get,
            idToken: idToken,
            queryItems: queryItems
        )
        return try await client.sendJSON(
            request,
            as: CursorPageResponseDTO<ConversationResponseDTO>.self
        )
    }

    // When the user searches the inbox, load one page matching the query.
    func searchConversations(
        query: String,
        page: Int,
        idToken: String,
        pageSize: Int = PaginationConstants.pageSize
    ) async throws -> SearchPageResponseDTO<ConversationResponseDTO> {
        let queryItems = [
            URLQueryItem(name: HTTPQueryKey.query, value: query),
            URLQueryItem(name: HTTPQueryKey.page, value: String(page)),
            URLQueryItem(name: HTTPQueryKey.size, value: String(pageSize))
        ]

        let request = client.makeRequest(
            baseURL: baseURL,
            path: APIEndpoints.Conversations.search,
            method: .get,
            idToken: idToken,
            queryItems: queryItems
        )
        return try await client.sendJSON(
            request,
            as: SearchPageResponseDTO<ConversationResponseDTO>.self
        )
    }
}
