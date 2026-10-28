import Foundation

nonisolated struct MultipartFormData {
    let body: Data
    let contentType: String

    init(
        textFields: [(name: String, value: String)],
        files: [MultipartFile] = []
    ) {
        var boundary = UUID().uuidString
        
        while textFields.contains(where: { $0.value.contains(boundary) })
            || files.contains(where: {
                $0.data.range(of: Data(boundary.utf8)) != nil
            }) {
            boundary = UUID().uuidString
        }
        
        let lineBreak = MultipartFormat.lineBreak
        let marker = MultipartFormat.boundaryMarker
        var encodedBody = Data()

        for field in textFields {
            let header = marker + boundary + lineBreak
                + MultipartFormat.fieldHeaderPrefix + field.name
                + MultipartFormat.fieldHeaderSuffix
                + lineBreak + lineBreak
            encodedBody.append(Data((header + field.value + lineBreak).utf8))
        }
        
        for file in files {
            let header = marker + boundary + lineBreak
                + MultipartFormat.fieldHeaderPrefix + file.fieldName
                + MultipartFormat.fieldHeaderSuffix
                + MultipartFormat.fileNameParameter + file.fileName
                + MultipartFormat.fieldHeaderSuffix + lineBreak
                + MultipartFormat.contentTypeHeaderPrefix + file.contentType
                + lineBreak + lineBreak

            encodedBody.append(Data(header.utf8))
            encodedBody.append(file.data)
            encodedBody.append(Data(lineBreak.utf8))
        }

        encodedBody.append(Data((marker + boundary + marker + lineBreak).utf8))
        body = encodedBody
        contentType = HTTPContentType.multipartFormData
            + MultipartFormat.boundaryParameter + boundary
    }
    
}
