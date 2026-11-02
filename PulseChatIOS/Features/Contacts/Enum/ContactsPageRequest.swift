nonisolated enum ContactsPageRequest {
    case contacts(cursor: String?, newer: Bool)
    case search(query: String, page: Int)
}
