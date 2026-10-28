//
//  LoginView.swift
//  PulseChatIOS
//
//  Created by Truc Huynh Anh Nguyen on 19/10/26.
//

import SwiftUI
import Foundation

struct LoginView: View {
    @State private var username = ""
    @State private var password = ""
    @FocusState private var focusedField: LoginField?
    @State private var didSubmitUsername = false
    @State private var didSubmitPassword = false
    @State private var viewModel: LoginViewModel
    @State private var loginTask: Task<Void, Never>?
    private let session: AppSession
    
    init(session: AppSession) {
        self.session = session
        _viewModel = State(
            initialValue: LoginViewModel(tokenStore: session.tokenStore)
        )
    }
    
    private var isUsernameValid: Bool {
        return !username
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .isEmpty
    }
    private var isPasswordValid: Bool {
        return !password.isEmpty
    }
    
    private func submitLoginForm() {
        guard loginTask == nil else { return }
        didSubmitUsername = true
        didSubmitPassword = true

        guard isUsernameValid else {
            focusedField = .username
            return
        }

        guard isPasswordValid else {
            focusedField = .password
            return
        }

        focusedField = nil
        
        let submittedUsername = username
        let submittedPassword = password

        loginTask = Task {
            defer { loginTask = nil }
            await viewModel.login(
                username: submittedUsername,
                password: submittedPassword
            )
            guard !Task.isCancelled, let user = viewModel.user else {
                return
            }
            password = ""
            session.completeLogin(user: user)
        }
    }
    
    private var canSubmit: Bool {
        return isUsernameValid && isPasswordValid && loginTask == nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppLayout.large) {
                FormFieldView(AppText.Account.username) {
                    TextField(AppText.Account.username, text: $username)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                        .textContentType(.username)
                        .focused($focusedField, equals: .username)
                        .submitLabel(.next)
                        .onSubmit {
                            didSubmitUsername = true
                            guard isUsernameValid else {
                                focusedField = .username
                                return
                            }
                            focusedField = .password
                        }
                }
                if didSubmitUsername && !isUsernameValid {
                    InlineErrorView(message: AppText.Login.usernameRequired)
                }
                FormFieldView(AppText.Account.password) {
                    SecureField(AppText.Account.password, text: $password)
                        .textContentType(.password)
                        .focused($focusedField, equals: .password)
                        .submitLabel(.done).onSubmit { submitLoginForm() }
                }
                if didSubmitPassword && !isPasswordValid {
                    InlineErrorView(message: AppText.Login.passwordRequired)
                }
                Button(action: submitLoginForm) {
                    ActionLoadingLabel(isLoading: loginTask != nil, title: AppText.Login.submitAction) {
                        Text(AppText.Login.submitAction)
                    }
                }
                .buttonStyle(PrimaryActionButtonStyle())
                .disabled(!canSubmit)
                if let message = viewModel.errorMessage {
                    InlineErrorView(message: message)
                }
            }
            .frame(maxWidth: AppLayout.formMaxWidth)
            .padding(AppLayout.large)
            .frame(maxWidth: .infinity)
        }
        .disabled(viewModel.isSubmitting)
        .appScreen()
        .navigationTitle(AppText.Login.title)
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear { loginTask?.cancel() }
    }
}

#Preview {
    NavigationStack {
        LoginView(session: AppSession())
    }
}
