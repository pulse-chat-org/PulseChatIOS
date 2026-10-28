enum SessionState {
    case restoring
    case signedOut
    case signedIn(AuthUserDTO)
    case failed
}
