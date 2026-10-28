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
        Form {
            TextField(AppText.Account.username, text: $username)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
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
            if didSubmitUsername && !isUsernameValid {
                Text(AppText.Login.usernameRequired)
                    .font(.footnote)
            }
            
            SecureField(AppText.Account.password, text: $password)
                .textContentType(.password)
                .focused($focusedField, equals: .password)
                .submitLabel(.done)
                .onSubmit {
                    submitLoginForm()
                }
            if didSubmitPassword && !isPasswordValid {
                Text(AppText.Login.passwordRequired)
                    .font(.footnote)
            }
            
            Button {
                submitLoginForm()
            } label: {
                Text(AppText.Login.submitAction)
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(
                        canSubmit ? Color(.onPrimary) : Color.secondary
                    )
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(!canSubmit)
            
            if viewModel.isSubmitting {
                ProgressView()
            }

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.footnote)
            }
        }
        .disabled(viewModel.isSubmitting)
        .scrollContentBackground(.hidden)
        .background(Color(.appBackground))
        .foregroundStyle(.primary)
        .tint(Color(.brandPrimary))
        .navigationTitle(AppText.Login.title)
        .onDisappear {
            loginTask?.cancel()
        }
    }
}

#Preview {
    NavigationStack {
        LoginView(session: AppSession())
    }
}
