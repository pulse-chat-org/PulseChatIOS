nonisolated enum MultipartFormat {
    static let lineBreak = "\r\n"
    static let boundaryMarker = "--"
    static let boundaryParameter = "; boundary="
    static let fieldHeaderPrefix = "Content-Disposition: form-data; name=\""
    static let fieldHeaderSuffix = "\""
    static let fileNameParameter = "; filename=\""
    static let contentTypeHeaderPrefix = "Content-Type: "
}
