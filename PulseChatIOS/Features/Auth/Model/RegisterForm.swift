import Foundation

struct RegisterForm {
    var username = ""
    var email = ""
    var password = ""
    var firstName = ""
    var lastName = ""

    func makeRegistrationRequest() -> RegisterRequestDTO? {
        let request = RegisterRequestDTO(
            username: username.trimmingCharacters(in: .whitespacesAndNewlines),
            email: email.trimmingCharacters(in: .whitespacesAndNewlines),
            password: password,
            firstName: firstName.trimmingCharacters(in: .whitespacesAndNewlines),
            lastName: lastName.trimmingCharacters(in: .whitespacesAndNewlines)
        )

        let requiredFields = [
            request.username,
            request.email,
            request.firstName,
            request.lastName
        ]

        guard requiredFields.allSatisfy({ !$0.isEmpty }),
              !password.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        else {
            return nil
        }

        return request
    }
}
