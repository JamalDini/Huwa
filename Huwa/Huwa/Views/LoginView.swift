//
//  LoginView.swift
//

import SwiftUI
import FirebaseAuth
import FirebaseAnalytics

struct LoginView: View {
    @Environment(AuthViewModel.self) private var auth

    
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var isShowingAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.spacingM) {
                    Image("Logo")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 44)
                        .foregroundStyle(Theme.brown)
                        .accessibilityLabel("Huwa")

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Welcome back")
                            .font(.largeTitle.bold())
                            .foregroundStyle(Theme.ink)
                        Text("Log in to keep exploring hobbies around Bahrain.")
                            .foregroundStyle(Theme.ink2)
                    }

                    HuwaTextField(title: "Email", text: $email, prompt: "you@example.com", systemImage: "envelope")
                        .keyboardType(.emailAddress)
                        .textContentType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    HuwaTextField(title: "Password", text: $password, prompt: "Enter your password", systemImage: "lock", isSecure: true)
                        .textContentType(.password)

                    HStack {
                        Spacer()
                        Button("Forgot password?") {
                            Task { await resetPassword() }
                        }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.brown)
                    }

                    
                    Button {
                        Task { await login() }
                    } label: {
                        LoadingLabel(title: "Log In", isLoading: isLoading)
                    }
                    .buttonStyle(.huwa(.primary))
                    .disabled(isLoading)

                    HStack(spacing: 4) {
                        Text("New to Huwa?")
                            .foregroundStyle(Theme.ink2)
                        NavigationLink("Create an account") {
                            SignUpView()
                        }
                        .fontWeight(.semibold)
                        .foregroundStyle(Theme.brown)
                    }
                    .font(.subheadline)
                    .frame(maxWidth: .infinity)

                    #if DEBUG
                    // Developers only: put the sample data in Firestore once
                    Button("Upload sample data") {
                        do {
                            try SampleData.upload()
                            presentAlert("Done", "Sample data uploaded to Firestore.")
                        } catch {
                            presentAlert("Upload Failed", error.localizedDescription)
                        }
                    }
                    .font(.footnote)
                    .frame(maxWidth: .infinity)
                    #endif
                }
                .padding()
                .frame(maxWidth: 500)
                .frame(maxWidth: .infinity)
            }
            .huwaScreenBackground()
            .alert(alertTitle, isPresented: $isShowingAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
        }
    }

    
    private func resetPassword() async {
        guard email.isValidEmail else {
            return presentAlert("Forgot Password", "Type your email above first, then tap Forgot password.")
        }
        do {
            try await Auth.auth().sendPasswordReset(withEmail: email)
            presentAlert("Check Your Email", "We sent a reset link to \(email).")
        } catch {
            presentAlert("Reset Failed", error.localizedDescription)
        }
    }

    private func login() async {
        guard !email.isEmpty else {
            return presentAlert("Missing Email", "Please enter your email address.")
        }
        guard email.isValidEmail else {
            return presentAlert("Invalid Email", "Please enter a valid email address.")
        }
        guard !password.isEmpty else {
            return presentAlert("Missing Password", "Please enter your password.")
        }
        isLoading = true
        defer { isLoading = false }
        do {
            try await auth.signIn(email: email, password: password)
            Analytics.logEvent(AnalyticsEventLogin, parameters: [AnalyticsParameterMethod: "email"])
            // Success: RootView switches to the tab bar of the user's role
        } catch {
            presentAlert("Login Failed", error.localizedDescription)
        }
    }

    private func presentAlert(_ title: String, _ message: String) {
        alertTitle = title
        alertMessage = message
        isShowingAlert = true
    }
}

#Preview {
    LoginView()
        .environment(AuthViewModel.preview())
}
