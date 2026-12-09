//
//  RootView.swifts
//

import SwiftUI

struct RootView: View {
    @Environment(AuthViewModel.self) private var auth

    var body: some View {
        Group {
            if auth.isCheckingSession {
                ProgressView("Loading...")
            } else if auth.user == nil && !auth.isPreview {
                LoginView()                                  // Signed out
            } else if let profile = auth.profile {
                if profile.isSuspended {
                    AccountProblemView(message: "This account is suspended. Contact the admin.")
                } else {
                    RoleTabView(role: profile.role)          // Signed in
                }
            } else {
                AccountProblemView(message: "This account has no Huwa profile yet.")
            }
        }
        .onAppear { auth.startListening() }
    }
}

/// Shown when the Firebase account has no usable profile.
struct AccountProblemView: View {
    @Environment(AuthViewModel.self) private var auth
    let message: String

    var body: some View {
        ContentUnavailableView {
            Label("Can't open your account", systemImage: "person.crop.circle.badge.exclamationmark")
        } description: {
            Text(message)
        } actions: {
            Button("Sign out") {
                try? auth.signOut()
            }
            .buttonStyle(.huwa(.primary, fullWidth: false))
        }
    }
}

#Preview {
    RootView()
        .environment(AuthViewModel.preview())
}
