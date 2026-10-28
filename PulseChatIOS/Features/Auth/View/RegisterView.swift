import SwiftUI

struct RegisterView: View {
    @Environment(AppSession.self) private var session
    @State private var form = RegisterForm()
    @State private var viewModel = RegisterViewModel()
    @State private var registrationTask: Task<Void, Never>?
    @State private var didSubmit = false
    @State private var accountCreated = false

    private func submitRegistration() {
        guard registrationTask == nil else { return }
        didSubmit = true
        guard let request = form.makeRegistrationRequest() else { return }

        registrationTask = Task {
            defer { registrationTask = nil }
            let succeeded = await viewModel.registerAccount(request: request)
            guard !Task.isCancelled else { return }
            if succeeded {
                form.password = ""
                accountCreated = true
            }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppLayout.large) {
                if accountCreated {
                    Text(AppText.Register.successMessage).font(.body)
                    NavigationLink { LoginView(session: session) } label: {
                        Text(AppText.Register.returnToLogin)
                    }
                    .buttonStyle(PrimaryActionButtonStyle())
                } else {
                    FormFieldView(AppText.Account.username) {
                        TextField(AppText.Account.username, text: $form.username)
                            .textContentType(.username)
                            .textInputAutocapitalization(.never).autocorrectionDisabled()
                    }
                    FormFieldView(AppText.Account.email) {
                        TextField(AppText.Account.email, text: $form.email)
                            .keyboardType(.emailAddress).textContentType(.emailAddress)
                            .textInputAutocapitalization(.never).autocorrectionDisabled()
                    }
                    FormFieldView(AppText.Account.password) {
                        SecureField(AppText.Account.password, text: $form.password)
                            .textContentType(.newPassword)
                    }
                    FormFieldView(AppText.Account.firstName) {
                        TextField(AppText.Account.firstName, text: $form.firstName)
                            .textContentType(.givenName).textInputAutocapitalization(.words)
                    }
                    FormFieldView(AppText.Account.lastName) {
                        TextField(AppText.Account.lastName, text: $form.lastName)
                            .textContentType(.familyName).textInputAutocapitalization(.words)
                    }
                    if didSubmit && form.makeRegistrationRequest() == nil {
                        InlineErrorView(message: AppText.Register.requiredFields)
                    }
                    Button(action: submitRegistration) {
                        ActionLoadingLabel(isLoading: registrationTask != nil, title: AppText.Register.submitAction) {
                            Text(AppText.Register.submitAction)
                        }
                    }
                    .buttonStyle(PrimaryActionButtonStyle())
                    .disabled(registrationTask != nil)
                    if let message = viewModel.errorMessage {
                        InlineErrorView(message: message)
                    }
                }
            }
            .disabled(registrationTask != nil)
            .frame(maxWidth: AppLayout.formMaxWidth)
            .padding(AppLayout.large)
            .frame(maxWidth: .infinity)
        }
        .appScreen()
        .navigationTitle(accountCreated ? AppText.Register.successTitle : AppText.Register.title)
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear {
            registrationTask?.cancel()
            form.password = ""
        }
    }
}
