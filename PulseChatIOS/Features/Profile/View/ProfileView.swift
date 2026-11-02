import SwiftUI
import PhotosUI

struct ProfileView: View {
    @Environment(AppSession.self) private var session
    @State private var isEditingProfile = false
    @State private var selectedAvatarItem: PhotosPickerItem?
    @State private var viewModel: ProfileViewModel
    @State private var isImportingAvatar = false
    @State private var avatarSelectionError: String?
    @State private var isShowingSignOutConfirmation = false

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

    private var isAvatarActionLoading: Bool {
        let isUploadingAvatar = viewModel.isUploadingAvatar
        return isImportingAvatar || isUploadingAvatar
    }

    var body: some View {
        List {
            if let user = viewModel.profile {
                Section {
                    VStack(spacing: AppLayout.medium) {
                        ProfileHeaderView(
                            username: user.username,
                            firstName: user.firstName,
                            lastName: user.lastName,
                            avatarURL: user.avatarUrl
                        )
                        PhotosPicker(
                            selection: $selectedAvatarItem,
                            matching: .images,
                            preferredItemEncoding: .current
                        ) {
                            ActionLoadingLabel(
                                isLoading: isAvatarActionLoading,
                                title: AppText.Profile.changeAvatar
                            ) {
                                Text(AppText.Profile.changeAvatar)
                            }
                        }
                        .disabled(
                            viewModel.isLoading
                                || viewModel.isSaving
                                || session.isSigningOut
                                || isImportingAvatar
                                || viewModel.isUploadingAvatar
                        )
                        .buttonStyle(SecondaryActionButtonStyle())
                        .frame(maxWidth: AppLayout.formMaxWidth)
                        if !isImportingAvatar && !viewModel.isUploadingAvatar {
                            if let error = avatarSelectionError ?? viewModel.avatarUploadError {
                                InlineErrorView(message: error)
                            }
                        }
                    }
                    .padding(.bottom, AppLayout.medium)
                    .listRowSeparator(.hidden)
                }
                Section(AppText.Profile.accountSection) {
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
            } else if viewModel.loadError == nil {
                ProfileSkeletonView()
            }
            Section {
                Button(role: .destructive) {
                    isShowingSignOutConfirmation = true
                } label: {
                    ActionLoadingLabel(
                        isLoading: session.isSigningOut,
                        title: AppText.Session.signOut,
                        spinnerTint: AppColors.danger
                    ) {
                        Text(AppText.Session.signOut)
                    }
                    .foregroundStyle(AppColors.danger)
                }
                .tint(AppColors.danger)
                .disabled(session.isSigningOut)
                if let error = session.signOutError {
                    InlineErrorView(message: error)
                }
            }
            Section {
                RetryActionView(error: viewModel.loadError, isDisabled: viewModel.isLoading) {
                    await viewModel.loadCurrentProfile()
                }
            }
        }
        .listStyle(.plain)
        .appScreen()
        .navigationTitle(AppText.Profile.title)
        .navigationBarTitleDisplayMode(.inline)
        .alert(
            AppText.Session.signOutTitle,
            isPresented: $isShowingSignOutConfirmation
        ) {
            Button(AppText.Session.confirmSignOut, role: .destructive) {
                Task { await session.signOut() }
            }
            Button(AppText.Actions.notNow, role: .cancel) {}
        } message: {
            Text(AppText.Session.signOutMessage)
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    isEditingProfile = true
                } label: {
                    Label(
                        AppText.Profile.editAction,
                        systemImage: ProfileActionSymbols.edit
                    )
                    .labelStyle(.iconOnly)
                }
                .help(AppText.Profile.editAction)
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
