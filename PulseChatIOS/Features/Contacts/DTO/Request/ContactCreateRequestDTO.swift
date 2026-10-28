nonisolated struct ContactCreateRequestDTO: Encodable {
    let userIDs: [String]

    enum CodingKeys: String, CodingKey {
        case userIDs = "userIds"
    }
}
