//
//  PulseChatIOSApp.swift
//  PulseChatIOS
//
//  Created by Truc Huynh Anh Nguyen on 16/10/26.
//

import SwiftUI

@main
struct PulseChatIOSApp: App {
    @State private var session = AppSession()
    var body: some Scene {
        WindowGroup {
            AppRootView()
                .environment(session)
                .tint(Color(.brandPrimary))
        }
    }
}
