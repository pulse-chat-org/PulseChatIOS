enum HTTPHeader {
    static let authorization = "Authorization"
    static let contentType = "Content-Type"
}

nonisolated enum HTTPContentType {
    static let json = "application/json"
    static let multipartFormData = "multipart/form-data"
    static let jpeg = "image/jpeg"
}

enum HTTPAuthorizationScheme {
    static let bearer = "Bearer"
}
