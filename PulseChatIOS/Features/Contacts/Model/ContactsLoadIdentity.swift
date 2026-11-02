import Foundation

nonisolated struct ContactsLoadIdentity: Hashable {
    let query: String
    let reloadID: UUID
}
