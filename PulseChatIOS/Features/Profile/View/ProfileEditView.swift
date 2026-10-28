import SwiftUI

struct ProfileEditView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var form: ProfileEditForm
    @State private var saveTask: Task<Void, Never>?
    @State private var errorMessage: String?
    private let viewModel: ProfileViewModel

    init(profile: ProfileResponseDTO, viewModel: ProfileViewModel) {
        _form = State(initialValue: ProfileEditForm(profile: profile))
        self.viewModel = viewModel
    }

    private func submitProfileChanges() {
        guard saveTask == nil else { return }
        guard let request = form.makeProfileUpdateRequest() else {
            errorMessage = AppText.Profile.invalidFields
            return
        }
        errorMessage = nil
        saveTask = Task {
            defer { saveTask = nil }
            let saved = await viewModel.saveCurrentProfile(request: request)
            guard !Task.isCancelled else { return }
            if saved { dismiss() }
            else { errorMessage = viewModel.saveError }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppLayout.large) {
                FormFieldView(AppText.Account.firstName) {
                    TextField(AppText.Account.firstName, text: $form.firstName)
                        .textContentType(.givenName)
                        .textInputAutocapitalization(.words)
                }
                FormFieldView(AppText.Account.lastName) {
                    TextField(AppText.Account.lastName, text: $form.lastName)
                        .textContentType(.familyName)
                        .textInputAutocapitalization(.words)
                }
                FormFieldView(AppText.Account.phoneNumber) {
                    TextField(AppText.Account.phoneNumber, text: $form.phoneNumber)
                        .textContentType(.telephoneNumber)
                        .keyboardType(.phonePad)
                }
                if let errorMessage { InlineErrorView(message: errorMessage) }
            }
            .disabled(saveTask != nil)
            .frame(maxWidth: AppLayout.formMaxWidth)
            .padding(AppLayout.large)
            .frame(maxWidth: .infinity)
        }
        .appScreen()
        .navigationTitle(AppText.Profile.editAction)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(AppText.Actions.cancel) { dismiss() }
                    .disabled(saveTask != nil)
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(action: submitProfileChanges) {
                    ActionLoadingLabel(isLoading: saveTask != nil, title: AppText.Actions.save) {
                        Text(AppText.Actions.save)
                    }
                }
                .disabled(saveTask != nil || viewModel.isLoading)
            }
        }
        .interactiveDismissDisabled(saveTask != nil)
        .onDisappear { saveTask?.cancel() }
    }
}
