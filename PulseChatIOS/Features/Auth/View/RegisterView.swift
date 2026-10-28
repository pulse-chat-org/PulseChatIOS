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
        Group {
            if accountCreated {
                VStack {
                    Text(AppText.Register.successMessage)
                    NavigationLink {
                        LoginView(session: session)
                    } label: {
                        Text(AppText.Register.returnToLogin)
                            .foregroundStyle(Color(.onPrimary))
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .tint(Color(.brandPrimary))
                }
                .padding()
            } else {
                Form {
                    TextField(AppText.Account.username, text: $form.username)
                        .textContentType(.username)
                    TextField(AppText.Account.email, text: $form.email)
                        .keyboardType(.emailAddress)
                        .textContentType(.emailAddress)
                    SecureField(AppText.Account.password, text: $form.password)
                        .textContentType(.newPassword)
                    TextField(AppText.Account.firstName, text: $form.firstName)
                        .textContentType(.givenName)
                    TextField(AppText.Account.lastName, text: $form.lastName)
                        .textContentType(.familyName)
                    if didSubmit && form.makeRegistrationRequest() == nil {
                        Text(AppText.Register.requiredFields)
                            .font(.footnote)
                    }
                    Button(action: submitRegistration) {
                        Text(AppText.Register.submitAction)
                            .frame(maxWidth: .infinity)
                            .foregroundStyle(Color(.onPrimary))
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    if viewModel.isRegistering { ProgressView() }
                    if let error = viewModel.errorMessage {
                        Text(error)
                            .font(.footnote)
                    }
                }
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .disabled(registrationTask != nil)
                .scrollContentBackground(.hidden)
                .background(Color(.appBackground))
                .foregroundStyle(.primary)
                .tint(Color(.brandPrimary))
            }
        }
        .navigationTitle(accountCreated ? AppText.Register.successTitle : AppText.Register.title)
        .onDisappear {
            registrationTask?.cancel()
            form.password = ""
        }
    }
}
