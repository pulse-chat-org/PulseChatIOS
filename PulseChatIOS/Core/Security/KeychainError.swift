import Security

nonisolated enum KeychainError: Error {
    case unexpectedStatus(OSStatus)
    case unexpectedData
}
