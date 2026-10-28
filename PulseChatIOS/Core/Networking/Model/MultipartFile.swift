import Foundation

nonisolated struct MultipartFile {
    let fieldName: String
    let fileName: String
    let contentType: String
    let data: Data
}
