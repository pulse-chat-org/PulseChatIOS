import Foundation

@MainActor
struct APIClient {
    private let session: URLSession

    init(session: URLSession? = nil) {
        self.session = session ?? .shared
    }

    func makeRequest(
        baseURL: URL,
        path: String,
        method: HTTPMethod,
        idToken: String? = nil,
        contentType: String? = nil,
        body: Data? = nil,
        queryItems: [URLQueryItem] = []
    ) -> URLRequest {
        let endpointURL = baseURL.appending(path: path)
        let requestURL = queryItems.isEmpty
            ? endpointURL
            : endpointURL.appending(queryItems: queryItems)
        var request = URLRequest(url: requestURL)
        request.httpMethod = method.rawValue
        if let idToken {
            request.setValue(
                "\(HTTPAuthorizationScheme.bearer) \(idToken)",
                forHTTPHeaderField: HTTPHeader.authorization
            )
        }
        if let contentType {
            request.setValue(contentType, forHTTPHeaderField: HTTPHeader.contentType)
        }
        request.httpBody = body
        return request
    }

    func send(_ request: URLRequest) async throws -> Data {
        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        guard HTTPStatusCode.successful.contains(httpResponse.statusCode) else {
            throw APIError.http(statusCode: httpResponse.statusCode)
        }
        return data
    }

    func sendJSON<Response: Decodable>(
        _ request: URLRequest,
        as responseType: Response.Type
    ) async throws -> Response {
        let data = try await send(request)
        return try JSONDecoder().decode(responseType, from: data)
    }
}
