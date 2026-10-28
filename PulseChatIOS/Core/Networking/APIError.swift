enum APIError: Error {
    case invalidResponse
    case http(statusCode: Int)
}
