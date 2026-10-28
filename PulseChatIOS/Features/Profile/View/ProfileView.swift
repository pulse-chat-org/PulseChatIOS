import SwiftUI
import PhotosUI

struct ProfileView: View {
    @Environment(AppSession.self) private var session
    @State private var isEditingProfile = false
    @State private var selectedAvatarItem: PhotosPickerItem?
    @State private var viewModel: ProfileViewModel
    @State private var isImportingAvatar = false
    @State private var avatarSelectionError: String?

    init(requestExecutor: AuthenticatedRequestExecutor) {
        _viewModel = State(
            initialValue: ProfileViewModel(requestExecutor: requestExecutor)
        )
    }
    
    private func importAndUploadAvatar(_ item: PhotosPickerItem) async {
        isImportingAvatar = true
        avatarSelectionError = nil
        defer {
            isImportingAvatar = false
            selectedAvatarItem = nil
        }

        do {
            guard let file = try await item.loadTransferable(
                type: PickedAvatarFile.self
            ) else {
                throw AvatarImageError.unreadableImage
            }

            await viewModel.uploadCurrentAvatar(from: file)
        } catch {
            guard !Task.isCancelled else { return }
            avatarSelectionError = AppText.Profile.avatarSelectionFailed
        }
    }

    var body: some View {
        Form {
            if let user = viewModel.profile {
                Section(AppText.Profile.accountSection) {
                    ProfileAvatarView(urlString: user.avatarUrl)
                        .frame(maxWidth: .infinity)
                    PhotosPicker(
                        selection: $selectedAvatarItem,
                        matching: .images,
                        preferredItemEncoding: .current
                    ) {
                        Text(AppText.Profile.changeAvatar)
                    }
                    .disabled(
                        viewModel.isLoading
                            || viewModel.isSaving
                            || session.isSigningOut
                            || isImportingAvatar
                            || viewModel.isUploadingAvatar
                    )
                    if isImportingAvatar || viewModel.isUploadingAvatar {
                        ProgressView()
                    } else if let error = avatarSelectionError ?? viewModel.avatarUploadError {
                        Text(error).font(.footnote)
                    }
                    LabeledContent(AppText.Account.username, value: user.username)
                    LabeledContent(AppText.Account.email, value: user.email)
                }
                Section(AppText.Profile.personalSection) {
                    LabeledContent(
                        AppText.Account.firstName,
                        value: user.firstName ?? AppText.Profile.notProvided
                    )
                    LabeledContent(
                        AppText.Account.lastName,
                        value: user.lastName ?? AppText.Profile.notProvided
                    )
                    LabeledContent(
                        AppText.Account.phoneNumber,
                        value: user.phoneNumber ?? AppText.Profile.notProvided
                    )
                }
            }
            Section {
                Button(role: .destructive) {
                    Task { await session.signOut() }
                } label: {
                    Text(AppText.Session.signOut)
                }
                .disabled(session.isSigningOut)
                if session.isSigningOut { ProgressView() }
                if let error = session.signOutError {
                    Text(error).font(.footnote)
                }
            }
            if viewModel.isLoading {
                ProgressView()
            }
            if let error = viewModel.loadError {
                Section {
                    Text(error).font(.footnote)
                    Button(AppText.Profile.retry) {
                        Task { await viewModel.loadCurrentProfile() }
                    }
                    .disabled(viewModel.isLoading)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color(.appBackground))
        .foregroundStyle(.primary)
        .tint(Color(.brandPrimary))
        .navigationTitle(AppText.Profile.title)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(AppText.Profile.editAction) {
                    isEditingProfile = true
                }
                .disabled(
                    viewModel.profile == nil
                        || viewModel.isLoading
                        || viewModel.isSaving
                        || session.isSigningOut
                        || isImportingAvatar
                        || viewModel.isUploadingAvatar
                )
            }
        }
        .sheet(isPresented: $isEditingProfile) {
            if let profile = viewModel.profile {
                NavigationStack {
                    ProfileEditView(profile: profile, viewModel: viewModel)
                }
            }
        }
        .task {
            await viewModel.loadCurrentProfile()
        }
        .task(id: selectedAvatarItem) {
            guard let item = selectedAvatarItem else { return }
            await importAndUploadAvatar(item)
        }
        .refreshable {
            await viewModel.loadCurrentProfile()
        }
    }
}
