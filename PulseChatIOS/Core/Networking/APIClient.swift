import Foundation

struct APIClient {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func send(_ request: URLRequest) async throws -> Data {
        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard HTTPStatusCode.successful.contains(
            httpResponse.statusCode
        ) else {
            throw APIError.http(statusCode: httpResponse.statusCode)
        }

        return data
    }
}
