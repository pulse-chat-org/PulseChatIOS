import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

actor AvatarImageProcessor {
    func createDownsampledImage(fileURL: URL) throws -> CGImage {
        try Task.checkCancellation()

        let sourceOptions: [CFString: Any] = [
            kCGImageSourceShouldCache: false
        ]
        guard let source = CGImageSourceCreateWithURL(
            fileURL as CFURL,
            sourceOptions as CFDictionary
        ) else {
            throw AvatarImageError.unreadableImage
        }

        let thumbnailOptions: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize:
                AvatarImagePolicy.maximumOutputPixelSize
        ]
        guard let image = CGImageSourceCreateThumbnailAtIndex(
            source,
            0,
            thumbnailOptions as CFDictionary
        ) else {
            throw AvatarImageError.unreadableImage
        }

        try Task.checkCancellation()
        return image
    }
    
    func prepareJPEGData(fileURL: URL) throws -> Data {
        let image = try createDownsampledImage(fileURL: fileURL)
        let output = NSMutableData()

        guard let destination = CGImageDestinationCreateWithData(
            output as CFMutableData,
            UTType.jpeg.identifier as CFString,
            1,
            nil
        ) else {
            throw AvatarImageError.encodingFailed
        }

        let properties: [CFString: Any] = [
            kCGImageDestinationLossyCompressionQuality:
                AvatarImagePolicy.jpegCompressionQuality
        ]
        CGImageDestinationAddImage(
            destination,
            image,
            properties as CFDictionary
        )

        guard CGImageDestinationFinalize(destination) else {
            throw AvatarImageError.encodingFailed
        }

        try Task.checkCancellation()
        guard output.length <= AvatarImagePolicy.maximumUploadFileBytes else {
            throw AvatarImageError.processedFileTooLarge
        }
        return output as Data
    }
}
