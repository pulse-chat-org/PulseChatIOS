enum APIEndpoints {
    enum Auth {
        static let login = "api/admin/auth/login"
        static let refresh = "api/admin/auth/refresh"
        static let register = "api/admin/auth/register"
    }
    
    enum Users {
        static let me = "api/users/me"
        static func publicProfile(userID: String) -> String {
            "api/users/\(userID)"
        }
    }
    
    enum Contacts {
        static let collection = "api/contacts"
        static let recommendations = "api/contacts/recommendations"
        static func relationship(userID: String) -> String {
            "api/contacts/relationship/\(userID)"
        }
        static func detail(contactID: String) -> String {
            "api/contacts/\(contactID)"
        }
        static let search = "api/contacts/search"
    }
    
    enum Conversations {
        static func direct(contactID: String) -> String {
            "api/conversations/direct/\(contactID)"
        }

        static func messages(conversationID: String) -> String {
            "api/conversations/\(conversationID)/messages"
        }
        static let collection = "api/conversations"
        static let search = "api/conversations/search"
    }
}
