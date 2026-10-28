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
        Form {
            TextField(AppText.Account.firstName, text: $form.firstName)
                .textContentType(.givenName)
            TextField(AppText.Account.lastName, text: $form.lastName)
                .textContentType(.familyName)
            TextField(AppText.Account.phoneNumber, text: $form.phoneNumber)
                .textContentType(.telephoneNumber)
                .keyboardType(.phonePad)
            if saveTask != nil { ProgressView() }
            if let errorMessage { Text(errorMessage).font(.footnote) }
        }
        .disabled(saveTask != nil)
        .scrollContentBackground(.hidden)
        .background(Color(.appBackground))
        .foregroundStyle(.primary)
        .tint(Color(.brandPrimary))
        .navigationTitle(AppText.Profile.editAction)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(AppText.Actions.cancel) { dismiss() }
                    .disabled(saveTask != nil)
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(AppText.Actions.save, action: submitProfileChanges)
                    .disabled(saveTask != nil || viewModel.isLoading)
            }
        }
        .interactiveDismissDisabled(saveTask != nil)
        .onDisappear { saveTask?.cancel() }
    }
}
