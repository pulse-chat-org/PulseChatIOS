import Foundation
import CoreTransferable
import UniformTypeIdentifiers

nonisolated struct PickedAvatarFile: Transferable, Sendable {
    let fileURL: URL

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(importedContentType: .image) { received in
            try Task.checkCancellation()
            let values = try received.file.resourceValues(forKeys: [.fileSizeKey])
            guard let size = values.fileSize else {
                throw AvatarImageError.unreadableImage
            }
            guard size <= AvatarImagePolicy.maximumSourceFileBytes else {
                throw AvatarImageError.sourceFileTooLarge
            }
            let destination = FileManager.default.temporaryDirectory
                .appendingPathComponent(UUID().uuidString)
            do {
                try FileManager.default.copyItem(at: received.file, to: destination)
                try Task.checkCancellation()
                return Self(fileURL: destination)
            } catch {
                try? FileManager.default.removeItem(at: destination)
                throw error
            }
        }
    }
}
