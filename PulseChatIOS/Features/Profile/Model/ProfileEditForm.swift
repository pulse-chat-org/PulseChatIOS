import Foundation

struct ProfileEditForm {
    var firstName: String
    var lastName: String
    var phoneNumber: String

    init(profile: ProfileResponseDTO) {
        firstName = profile.firstName ?? ""
        lastName = profile.lastName ?? ""
        phoneNumber = profile.phoneNumber ?? ""
    }

    func makeProfileUpdateRequest() -> ProfileUpdateRequestDTO? {
        let request = ProfileUpdateRequestDTO(
            firstName: firstName.trimmingCharacters(in: .whitespacesAndNewlines),
            lastName: lastName.trimmingCharacters(in: .whitespacesAndNewlines),
            phoneNumber: phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        guard request.firstName.utf16.count <= ProfileValidation.maximumNameLength,
              request.lastName.utf16.count <= ProfileValidation.maximumNameLength,
              request.phoneNumber.utf16.count <= ProfileValidation.maximumPhoneNumberLength
        else { return nil }
        return request
    }
}
