
import Foundation

enum AppEnvironment: String {
    case local
    case staging

    private static let infoKey = "AppEnvironment"

    static let current: AppEnvironment = {
        guard
            let value = Bundle.main.object(
                forInfoDictionaryKey: infoKey
            ) as? String,
            let environment = AppEnvironment(rawValue: value)
        else {
            fatalError("Missing or invalid AppEnvironment configuration.")
        }

        return environment
    }()
}
