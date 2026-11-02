nonisolated enum MessageHistoryDirection {
    case older
    case newer

    var requestsNewer: Bool {
        switch self {
        case .older: false
        case .newer: true
        }
    }
}
