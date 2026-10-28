import Foundation

enum AppConfiguration {
    private static let apiBaseURLKey = "APIBaseURL"
    private static let allowedSchemes: Set<String> = ["http", "https"]

    static let apiBaseURL: URL = {
        guard
            let value = Bundle.main.object(
                forInfoDictionaryKey: apiBaseURLKey
            ) as? String,
            let url = URL(string: value),
            let scheme = url.scheme,
            allowedSchemes.contains(scheme),
            let host = url.host,
            !host.isEmpty
        else {
            fatalError("Missing or invalid APIBaseURL configuration.")
        }

        return url
    }()
    
    static let keychainService: String = {
        guard let identifier = Bundle.main.bundleIdentifier else {
            fatalError("Missing app bundle identifier.")
        }
        return identifier
    }()
}
