enum AppText {
    enum Loading {
        static let inProgress = "Loading"
    }
    enum Brand {
        static let appName = "Pulse Chat"
    }
    
    enum Account {
        static let username = "Username"
        static let email = "Email"
        static let password = "Password"
        static let firstName = "First name"
        static let lastName = "Last name"
        static let phoneNumber = "Phone number"
    }

    enum Welcome {
        static let loginAction = "Log in"
        static let registerAction = "Register"
    }

    enum Login {
        static let title = "Log in"
        static let submitAction = "Log in"
        static let usernameRequired = "Username is required."
        static let passwordRequired = "Password is required."
        static let invalidCredentials = "Incorrect username or password."
        static let requestFailed = "Unable to log in. Please try again."
    }
    
    enum Register {
        static let accountExists = "Email or username is already in use."
        static let registrationUnavailable = "Registration is currently unavailable."
        static let requestFailed = "Unable to confirm registration. Try logging in if you already submitted."
        static let title = "Register account"
        static let submitAction = "Register"
        static let requiredFields = "Please complete all fields."
        static let successTitle = "Register successfully"
        static let successMessage = "You can now log in with your username and password."
        static let returnToLogin = "Continue to login"
    }

    enum Session {
        static let restoreFailed = "Unable to restore your session."
        static let signOut = "Log out on this device"
        static let signOutFailed = "Unable to log out. Please try again."
        static let signOutTitle = "Log out?"
        static let confirmSignOut = "Log out"
        static let signOutMessage = "You will need to log in again on this device."
    }
    
    enum Profile {
        static let title = "Profile"
        static let accountSection = "Account"
        static let personalSection = "Personal information"
        static let notProvided = "Not provided"
        static let loadFailed = "Unable to load your profile. Please try again."
        static let editAction = "Edit profile"
        static let invalidFields = "One or more fields exceed the allowed length."
        static let saveFailed = "Unable to confirm changes. Reload your profile before retrying."
        static let changeAvatar = "Change avatar"
        static let avatarUploadFailed =
            "Unable to confirm avatar changes. Reload your profile before retrying."
        static let avatarSelectionFailed = "Unable to read the selected image."
    }
    
    enum Actions {
        static let notNow = "Not now"
        static let save = "Save"
        static let cancel = "Cancel"
        static let retry = "Try again"
    }
    
    enum Contacts {
        static let title = "Contacts"
        static let emptyMessage = "No contacts yet."
        static let loadFailed = "Unable to load contacts. Please try again."
        static let recommendationsTitle = "Add contacts"
        static let recommendationsEmpty = "No suggestions available."
        static let recommendationsLoadFailed =
            "Unable to load suggestions. Please try again."
        static let addFailed =
            "Unable to confirm this contact. Refresh contacts before retrying."
        static let addAction = "Add"
        static let searchPrompt = "Search contacts"
        static let clearSearch = "Clear search"
        static let searchEmptyMessage = "No matching contacts."
        static let pageLoadFailed = "Unable to load this page. Try again or refresh contacts."
    }
    
    enum PublicProfile {
        static let title = "Profile"
        static let loadFailed = "Unable to load this profile. Please try again."
        static let relationshipLoadFailed = "Unable to check this contact relationship. Please reload this profile."
        static let removeContactAction = "Remove contact"
        static let removeContactTitle = "Remove this contact?"
        static let removeContactMessage = "This removes the contact relationship, not their account."
        static let removeContactFailed = "Unable to confirm removal. Reload this profile before retrying."
        static let notInContacts = "This person is not in your contacts."
        static let relationshipSection = "Contact"
        static let alias = "Contact name"
    }
    
    enum Chat {
        static let title = "Chat"
        static let openAction = "Message"
        static let emptyHistory = "No messages yet."
        static let loadFailed = "Unable to open this conversation. Please try again."
        static let deletedMessage = "Message deleted"
        static let unsupportedMessage = "Unsupported message"
        static let olderLoadFailed = "Unable to load earlier messages. Try again."
        static let latestAction = "Latest messages"
    }
    
    enum Conversations {
        static let title = "Conversations"
        static let empty = "No conversations yet."
        static let loadFailed = "Unable to load conversations. Try again."
        static let pageLoadFailed = "Unable to load more conversations. Try again."
    }
}
