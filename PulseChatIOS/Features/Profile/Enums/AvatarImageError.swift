nonisolated enum AvatarImageError: Error {
    case unreadableImage
    case sourceFileTooLarge
    case encodingFailed
    case processedFileTooLarge
}
