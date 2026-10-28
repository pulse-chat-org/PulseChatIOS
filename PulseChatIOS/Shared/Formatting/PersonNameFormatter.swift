import Foundation

nonisolated enum PersonNameFormatter {
    private static let separator = " "

    static func displayName(
        username: String,
        firstName: String?,
        lastName: String?,
        alias: String? = nil
    ) -> String {
        if let alias = alias?.trimmingCharacters(in: .whitespacesAndNewlines),
           !alias.isEmpty {
            return alias
        }
        let parts = [firstName, lastName].compactMap {
            $0?.trimmingCharacters(in: .whitespacesAndNewlines)
        }.filter { !$0.isEmpty }
        let fullName = parts.joined(separator: separator)
        return fullName.isEmpty ? username : fullName
    }
}
