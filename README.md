# Pulse Chat — Native iOS App (SwiftUI)

Native iOS client for Pulse Chat, written in Swift and SwiftUI. It is a native rewrite, built as a learning course, of the [React Native app](https://github.com/pulse-chat-org/PulseChatApp), and it talks to the same Spring Boot backend.

## Features

- **Welcome, register, log in**: register with username, email, password, first and last name; log in with username and password. Wrong credentials, an existing account (`409`) and disabled registration (`403`) each get their own error message.
- **Persistent session**: tokens are stored in the Keychain. On launch the app restores the session by loading the current user, refreshes expired tokens automatically, and shows a retry screen if restoring fails. Sign out asks for confirmation, then deletes the stored tokens from the device.
- **Contacts tab**: an infinite-scrolling contact list with pull-to-refresh and server-side search that waits for you to pause typing. A contact's alias is shown when one is set.
- **Add contacts**: a list of suggested users from the backend; tap to add one.
- **Public profile**: another user's profile and your relationship with them (alias), with actions to remove the contact or open a direct chat.
- **Conversations**: an inbox opened from the Contacts toolbar, with unread counts and infinite scrolling.
- **Direct chat history**: opens or creates a direct conversation and shows its history with the newest message at the bottom. Older messages load as you scroll up, and a toolbar button jumps back to the latest. Text messages are shown as written; deleted and non-text messages show a placeholder. Sending messages and realtime updates are not implemented yet.
- **Profile tab**: view your profile, edit first name, last name and phone number, and change your avatar from Photos. The avatar is downsampled to at most 1024 px and uploaded as a JPEG of up to 5 MB.
- **Appearance and devices**: Light and Dark appearance through asset-catalog color sets. The app is universal (iPhone and iPad).

## Tech Stack

| Area | Details |
|---|---|
| Language | Swift in Swift 5 language mode, with the Xcode 26 concurrency settings: default `MainActor` isolation, Approachable Concurrency, and the `MemberImportVisibility` upcoming feature. Code uses async/await and actors. |
| UI | SwiftUI (`NavigationStack`, `TabView`, `PhotosPicker`) and Observation (`@Observable`) |
| UIKit | `UICollectionViewController` with a compositional list layout, a diffable data source and `UIHostingConfiguration` cells, wrapped for SwiftUI as `InfiniteList` |
| System frameworks | Foundation `URLSession`, Security (Keychain), PhotosUI, ImageIO and CoreGraphics (avatar processing) |
| Minimum iOS | 26.2 |
| Xcode | Created and last upgraded with Xcode 26.3; any Xcode that ships the iOS 26.2 SDK or newer should work |
| Dependencies | None. The project has no Swift Package Manager references and no Podfile. |

## Related Repositories

| Repository | Role |
|---|---|
| [PulseChatIOS](https://github.com/pulse-chat-org/PulseChatIOS) | This repo: the native iOS client (Swift/SwiftUI) |
| [PulseChatApp](https://github.com/pulse-chat-org/PulseChatApp) | The React Native app that this client re-implements |
| [pulse-chat-backend](https://github.com/pulse-chat-org/pulse-chat-backend) | The Spring Boot backend API used by both clients |

All three repositories are private to the `pulse-chat-org` organization.

## Project Structure

```text
PulseChatIOS/
├── Config/                    Build settings and Info.plist for each environment
│   ├── Local.xcconfig         Local environment settings (includes Local.override.xcconfig)
│   ├── Staging.xcconfig       Staging environment settings (includes Staging.override.xcconfig)
│   ├── *.override.xcconfig.example  Templates for the git-ignored API_BASE_URL overrides
│   ├── LocalInfo.plist        Info.plist for Local (adds local-network access)
│   └── AppInfo.plist          Info.plist for Staging
├── PulseChatIOS/              App sources (file-system-synchronized group)
│   ├── App/                   @main entry, root view, tab bar, AppSession and SessionState
│   ├── Core/
│   │   ├── Configuration/     Reads APIBaseURL from Info.plist
│   │   ├── Networking/        APIClient, APIError, endpoints, HTTP constants, page DTOs, multipart encoder
│   │   └── Security/          KeychainStore (generic-password items)
│   ├── Features/
│   │   ├── Auth/              Login, registration, token storage and refresh
│   │   ├── Chat/              Conversations inbox and direct message history
│   │   ├── Contacts/          Contact list, search and recommendations
│   │   ├── Profile/           Own profile, profile editing, avatar upload, public profiles
│   │   └── Welcome/           Signed-out landing screen
│   ├── Shared/
│   │   ├── Constants/         Layout, text and color constants
│   │   ├── Formatting/        Display-name formatting (alias, then full name, then username)
│   │   ├── InfiniteList/      Reusable paged list: a SwiftUI API over a UIKit collection view
│   │   ├── Pagination/        Boundary-visibility helper used by InfiniteList
│   │   ├── Style/             Button styles and view modifiers
│   │   └── View/              Reusable views (avatar, person row, errors, skeletons, retry)
│   └── Assets.xcassets/       App icon, logo, Light/Dark color sets
├── PulseChatIOS.xcodeproj/    One app target and two shared schemes
└── docs/guidelines/           Release and TestFlight notes (in Vietnamese)
```

Each feature folder is split into layers. Features only have the layers they need; `Welcome/`, for example, has only `View/`.

| Folder | Contents | Example |
|---|---|---|
| `Constants/` | Named constants: API values, SF Symbol names, limits, layout | `ContactSearchConstants` |
| `DTO/Request`, `DTO/Response` | Codable types that mirror the backend JSON | `LoginRequestDTO`, `ContactResponseDTO` |
| `Enum/` or `Enums/` | Feature enums and error types | `AuthError`, `MessageHistoryDirection` |
| `Model/` | App-side models and form state | `AuthTokens`, `ProfileEditForm` |
| `Service/` | Structs that build and send API requests, plus helpers such as the avatar image processor | `ContactsService`, `AvatarImageProcessor` |
| `Storage/` | Persistence (Auth only) | `TokenStore` |
| `View/` | SwiftUI screens and components | `ContactsView` |
| `ViewModel/` | `@MainActor @Observable` screen state and async actions | `ContactsViewModel` |

## Architecture

### App structure (MVVM)

- [`PulseChatIOSApp`](PulseChatIOS/App/PulseChatIOSApp.swift) creates one [`AppSession`](PulseChatIOS/App/Session/AppSession.swift) and puts it in the SwiftUI environment.
- [`AppRootView`](PulseChatIOS/App/AppRootView.swift) switches on `SessionState`:

  | State | Screen |
  |---|---|
  | `restoring` | loading view |
  | `signedOut` | `WelcomeView` |
  | `signedIn` | `MainTabView` (Contacts and Profile tabs) |
  | `failed` | error message with a Retry button |

- Each screen's View owns its ViewModel in `@State`. ViewModels are `@MainActor @Observable` classes that expose `private(set)` state and async actions, and they call the feature's Service.
- Dependencies are passed through initializers. `AppSession` builds `TokenStore`, `TokenRefresher` and `AuthenticatedRequestExecutor`, and views pass the executor into their ViewModels. Services default to `AppConfiguration.apiBaseURL` and a new `APIClient`; both can be overridden through init parameters.

### Networking

- [`APIClient`](PulseChatIOS/Core/Networking/APIClient.swift) builds a `URLRequest` from the base URL, path, query items, an optional `Authorization: Bearer <idToken>` header and an optional content type, then sends it with `URLSession`. Any non-2xx response throws `APIError.http(statusCode:)`, and `sendJSON` decodes the body with `JSONDecoder`.
- All API paths live in [`APIEndpoints`](PulseChatIOS/Core/Networking/Constants/APIEndpoints.swift), grouped as auth, users, contacts and conversations.
- Auth and contacts requests send JSON bodies. Profile edits and avatar uploads send a `PATCH` to `api/users/me` with a body encoded by [`MultipartFormData`](PulseChatIOS/Core/Networking/MultipartFormData.swift).

### Authentication, token storage and refresh

```mermaid
flowchart LR
    V["SwiftUI View"] --> VM["ViewModel (@Observable)"]
    VM --> EX["AuthenticatedRequestExecutor"]
    EX --> TS["TokenStore (actor)"]
    TS --> KC["KeychainStore"]
    EX -- "expired or 401" --> TR["TokenRefresher"]
    TR --> AS["AuthService"]
    TR --> TS
    EX -- "idToken" --> SV["Feature Service"]
    SV --> AC["APIClient"]
    AS --> AC
    AC -- "URLSession" --> BE[("Spring Boot backend")]
```

1. **Login**: the login call returns `idToken`, `refreshToken` and `expiresIn`. These become `AuthTokens` with an absolute `expiresAt`. The app then loads the current user, and only after that does `TokenStore.replaceSession` save the tokens.
2. **Storage**: [`TokenStore`](PulseChatIOS/Features/Auth/Storage/TokenStore.swift) is an actor that saves the tokens as JSON in one Keychain generic-password item, accessible after first unlock and only on this device. The Keychain service name is the app's bundle identifier. Local and Staging have different bundle identifiers, so each keeps its own session.
3. **Authenticated calls**: every call that needs a token goes through [`AuthenticatedRequestExecutor`](PulseChatIOS/Features/Auth/Service/AuthenticatedRequestExecutor.swift) as `executeAuthenticatedRequest { idToken in ... }`, which:
   - reads the stored tokens and throws `AuthError.missingSession` if there are none
   - refreshes first if the tokens have expired
   - runs the request and, on a `401` when no refresh has happened yet, refreshes once and retries
4. **Single refresh**: [`TokenRefresher`](PulseChatIOS/Features/Auth/Service/TokenRefresher.swift) shares one in-flight refresh between concurrent callers, so parallel requests do not refresh twice.
5. **Session generation**: `TokenStore` keeps a generation UUID that changes on login and sign-out. Refresh writes and responses that belong to an older generation fail with `AuthError.sessionChanged`, and ViewModels ignore that error.
6. **Restore on launch**: `SessionService.restore()` loads `api/users/me` through the executor. No stored tokens or a `401` lead to the signed-out state; any other error leads to `failed`.
7. **Sign out** deletes the Keychain item. The app does not call any backend logout endpoint.

### Configuration flow

Values travel from xcconfig to build settings, then to Info.plist, then to Swift.

| xcconfig setting | Where it ends up | Read by |
|---|---|---|
| `API_BASE_URL` | `APIBaseURL` key in the environment's Info.plist | [`AppConfiguration.apiBaseURL`](PulseChatIOS/Core/Configuration/AppConfiguration.swift), checked at launch; the app stops with `fatalError` if the value is missing, does not use `http` or `https`, or has no host |
| `APP_BUNDLE_IDENTIFIER` | `PRODUCT_BUNDLE_IDENTIFIER` | iOS, and `AppConfiguration.keychainService` (the Keychain service name) |
| `APP_DISPLAY_NAME` | `CFBundleDisplayName`, through a generated Info.plist key | the home screen |
| `APP_ENVIRONMENT` | `AppEnvironment` key in the Info.plist | nothing yet; no Swift code reads it |
| `INFOPLIST_FILE` | picks `LocalInfo.plist` or `AppInfo.plist` | the build system |

### Lists and pagination

- [`InfiniteList`](PulseChatIOS/Shared/InfiniteList/InfiniteList.swift) is a generic SwiftUI view backed by a UIKit `UICollectionViewController`. It uses a diffable data source and renders each SwiftUI row with `UIHostingConfiguration`.
- It has two modes:
  - `.standard` loads the next page at the bottom. Contacts and Conversations use it.
  - `.reverse` starts at the bottom and loads older items at the top while keeping the scroll position. Chat uses it.
- A page request starts when the boundary row is at least 50% visible. The list runs at most one page task and cancels it when the dataset changes or the view disappears. It also provides Retry, pull-to-refresh, an empty state, optional skeleton placeholders and programmatic scrolling.
- Each feature supplies the API call (`fetchNextPage`) and its own cursor rules. ViewModels drop duplicate items by `id` and reject a page whose cursor does not advance.
- The backend uses two paging shapes:

| Shape | DTO | Used for | Page size |
|---|---|---|---|
| Cursor | `CursorPageResponseDTO` (`nextCursor`, `hasMore`) | contacts, conversations | 10 |
| Cursor | `MessagePageResponseDTO` (`nextCursor`, `hasMore`) | message history | 30 |
| Page number | `SearchPageResponseDTO` (`nextPage`, `hasMore`) | contact search | 10 |

## Getting Started

### Prerequisites

- macOS with Xcode 26.3, or another Xcode that includes the iOS 26.2 SDK or newer.
- An iOS 26.2 or later Simulator runtime, or a device running iOS 26.2 or later.
- For Local only: a running [pulse-chat-backend](https://github.com/pulse-chat-org/pulse-chat-backend) on your Mac; see that repository's README.
- For physical devices: an Apple Developer team for signing. The project file has a fixed `DEVELOPMENT_TEAM`, so choose your own team under the target's **Signing & Capabilities** (signing is Automatic). You may also need to change `APP_BUNDLE_IDENTIFIER` in the xcconfig to an ID your team can register.
- No dependency installation or package resolution is needed.

### Configuration

The project has one app target. Each environment has its own scheme, xcconfig and Info.plist:

| | Local | Staging |
|---|---|---|
| Scheme | `PulseChatIOS-Local` | `PulseChatIOS-Staging` |
| Build configuration (Run, Test, Analyze / Profile, Archive) | `Debug` / `Release` | `Debug-Staging` / `Release-Staging` |
| xcconfig | [`Config/Local.xcconfig`](Config/Local.xcconfig) | [`Config/Staging.xcconfig`](Config/Staging.xcconfig) |
| Info.plist | [`Config/LocalInfo.plist`](Config/LocalInfo.plist) | [`Config/AppInfo.plist`](Config/AppInfo.plist) |
| `API_BASE_URL` | Local backend URL (plain HTTP, your Mac's LAN address) | Staging backend URL (HTTPS) |
| `APP_DISPLAY_NAME` | Pulse Chat iOS Local | Pulse Chat iOS Staging |
| `APP_BUNDLE_IDENTIFIER` | `.local` variant | `.staging` variant |
| Local-network access | Yes: `NSAllowsLocalNetworking` and a Local Network usage description | No: default App Transport Security, so the URL must be HTTPS |
| Distribution | Local builds only | TestFlight, see [docs/guidelines](docs/guidelines/README.md) |

Because the bundle identifiers differ, both apps can be installed side by side, each with its own Keychain session.

**Pointing at a backend.** The tracked xcconfig files leave `API_BASE_URL` empty and optionally include a git-ignored override, so backend addresses never enter Git. Create the override for each environment you run (Mac, repo root):

```sh
cp Config/Local.override.xcconfig.example Config/Local.override.xcconfig
cp Config/Staging.override.xcconfig.example Config/Staging.override.xcconfig
```

Then set `API_BASE_URL` in each override. In xcconfig files `//` starts a comment, so write the scheme separator as `/$()/`:

```text
API_BASE_URL = http:/$()/<your-mac-lan-ip>:<backend-port>
```

Use the server root without a trailing `/api`; the app appends paths such as `api/auth/login` itself. If an override is missing, `API_BASE_URL` stays empty and the app stops at launch with a configuration error.

**Common run steps (both environments):**

1. Open `PulseChatIOS.xcodeproj` in Xcode.
2. Select the environment's scheme from the table above. Each scheme already maps every action to the right build configuration, so no Edit Scheme changes are needed.
3. Choose a Simulator or a connected device.
4. Run with Product > Run (⌘R).

### Run locally

1. Start the backend on your Mac and check that it is reachable at the address you are about to configure.
2. In `Config/Local.override.xcconfig` (created from [`Local.override.xcconfig.example`](Config/Local.override.xcconfig.example)), set `API_BASE_URL` to your Mac's LAN IP and the backend's port.
   - **Simulator**: it shares the Mac's network, so the Mac's LAN IP works, and so does `localhost`.
   - **Device**: the phone must be on the same network as the Mac; there, `localhost` means the phone itself. The first time the app connects, iOS asks for Local Network access; allow it.
3. Follow the common run steps with the `PulseChatIOS-Local` scheme.

Only the Local Info.plist allows local-network connections, so a plain-HTTP backend on your LAN works only with the Local scheme.

Command-line build (build only; run the app from Xcode):

```sh
xcodebuild -project PulseChatIOS.xcodeproj \
  -scheme PulseChatIOS-Local -configuration Debug \
  -destination 'generic/platform=iOS Simulator' build
```

### Run against staging

1. You do not need a local backend. In `Config/Staging.override.xcconfig` (created from [`Staging.override.xcconfig.example`](Config/Staging.override.xcconfig.example)), set `API_BASE_URL` to the staging backend's HTTPS URL; ask the project owner for it.
2. Follow the common run steps with the `PulseChatIOS-Staging` scheme, on a Simulator or a device. The app uses the staging backend's accounts and data, so register in the app or log in with an existing staging account.
3. **Archive for TestFlight** (staging only, because only Staging builds are distributed): with `PulseChatIOS-Staging` selected and a device or Any iOS Device (arm64) as the destination, choose Product > Archive; the scheme archives with `Release-Staging`. The full flow is in [`FIRST_TESTFLIGHT.md`](docs/guidelines/FIRST_TESTFLIGHT.md), which is written in Vietnamese.
   - The target's build settings contain a numeric `INSTALL_GROUP` override that only fits one machine. It is a workaround for an archive error described in that document. Check or remove it before archiving on a different Mac.

Command-line build (build only; run the app from Xcode):

```sh
xcodebuild -project PulseChatIOS.xcodeproj \
  -scheme PulseChatIOS-Staging -configuration Debug-Staging \
  -destination 'generic/platform=iOS Simulator' build
```

## Testing

There are no test targets yet. The project has a single app target, and the Test action in both shared schemes lists no test bundles. So far, testing has been manual: [`FIRST_TESTFLIGHT.md`](docs/guidelines/FIRST_TESTFLIGHT.md) records a manual check on staging of the first release's scope.

## Demo

### Screenshots

### Video
