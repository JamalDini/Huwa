//
//  SignUpView.swift
//

import SwiftUI
import FirebaseAnalytics

struct SignUpView: View {
    @Environment(AuthViewModel.self) private var auth
    @State private var step = 1
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var agreed = false
    @State private var interests: [String] = []
    @State private var isLoading = false
    @State private var isShowingAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                StepProgress(step: step, total: 2, title: step == 1 ? "Your details" : "Interests")
                if step == 1 {
                    HuwaTextField(title: "First name", text: $firstName, prompt: "e.g. Sara", systemImage: "person")
                    HuwaTextField(title: "Last name", text: $lastName, prompt: "e.g. Ali", systemImage: "person")
                    HuwaTextField(title: "Email", text: $email, prompt: "you@example.com", systemImage: "envelope")
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                    HuwaTextField(title: "Password", text: $password, prompt: "At least 8 characters", systemImage: "lock", isSecure: true, helperText: "At least 8 characters, including a number")
                    HuwaTextField(title: "Confirm password", text: $confirmPassword, prompt: "Re-enter password", systemImage: "lock", isSecure: true)
                    Checkbox(isOn: $agreed, label: "I agree to the Terms of Use and Privacy Policy.")
                    Button("Continue") {
                        checkStepOne()
                    }
                    .buttonStyle(.huwa(.primary))
                } else {
                    Text("What are you into?")
                        .font(.largeTitle.bold())
                        .foregroundStyle(Theme.ink)
                    Text("Pick at least 3. We use these to recommend activities near you, and you can change them any time in Profile.")
                        .foregroundStyle(Theme.ink2)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 150))], spacing: 12) {
                        ForEach(Category.all) { category in
                            interestCard(category)
                        }
                    }
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .safeAreaInset(edge: .bottom) {
            if step == 2 {
                VStack(spacing: Theme.spacingS) {
                    Text("Tap the hobbies you like (at least 3)")
                        .font(.footnote)
                        .foregroundStyle(Theme.ink2)
                    Button {
                        Task { await createAccount() }
                    } label: {
                        LoadingLabel(title: "Continue", isLoading: isLoading)
                    }
                    .buttonStyle(.huwa(.primary))
                    .disabled(isLoading)
                }
                .padding()
                .background(Theme.card)
            }
        }
        .navigationTitle("Create account")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if step == 2 {
                Button("Back") { step = 1 }
            }
        }
        .alert(alertTitle, isPresented: $isShowingAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
    }

    
    func interestCard(_ category: Category) -> some View {
        let isOn = interests.contains(category.name)
        return Button {
            toggle(category.name)
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top) {
                    CategoryIcon(symbol: category.symbol, size: 40)
                    Spacer()
                    Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                        .font(.title3)
                        .foregroundStyle(isOn ? Theme.brown : Theme.ink3)
                }
                Text(category.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.ink)
            }
            .huwaCard(padding: 12)
            .overlay {
                RoundedRectangle(cornerRadius: Theme.cornerRadius)
                    .stroke(isOn ? Theme.brown : Theme.line, lineWidth: isOn ? 2 : 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    func checkStepOne() {
        guard !firstName.isEmpty, !lastName.isEmpty else {
            return presentAlert("Missing Name", "Please enter your first and last name.")
        }
        guard email.isValidEmail else {
            return presentAlert("Invalid Email", "Please enter a valid email address.")
        }
        guard password.count >= 8, password.contains(where: { $0.isNumber }) else {
            return presentAlert("Weak Password", "Password needs at least 8 characters and a number.")
        }
        guard password == confirmPassword else {
            return presentAlert("Password Mismatch", "Passwords do not match. Please try again.")
        }
        guard agreed else {
            return presentAlert("Terms", "Please accept the Terms of Use and Privacy Policy.")
        }
        step = 2
    }

    func toggle(_ name: String) {
        if let index = interests.firstIndex(of: name) {
            interests.remove(at: index)
        } else {
            interests.append(name)
        }
    }

    /// The role comes from the email ending.
    func roleFor(email: String) -> UserRole {
        let value = email.lowercased()
        if value.hasSuffix("@host.huwa.bh") { return .host }
        if value.hasSuffix("@provider.huwa.bh") { return .provider }
        if value.hasSuffix("@admin.huwa.bh") { return .admin }
        return .explorer
    }

    func createAccount() async {
        guard interests.count >= 3 else {
            return presentAlert("Interests", "Pick at least 3 interests.")
        }
        isLoading = true
        defer { isLoading = false }
        
        let auth = self.auth
        var user = AppUser(firstName: firstName, lastName: lastName, email: email.lowercased(), role: roleFor(email: email), interests: interests, homeArea: "Manama", bio: "", photoURL: nil, points: 0, isProfilePublic: true, isSuspended: false, followingIds: [], savedActivityIds: [], searchRadiusKm: 10, businessName: nil)
        do {
            
            user.id = try await auth.signUp(email: user.email, password: password)
            try auth.saveProfile(user)
            Analytics.logEvent(AnalyticsEventSignUp, parameters: [AnalyticsParameterMethod: "email"])
           
        } catch {
            presentAlert("Registration Failed", error.localizedDescription)
        }
    }

    private func presentAlert(_ title: String, _ message: String) {
        alertTitle = title
        alertMessage = message
        isShowingAlert = true
    }
}

#Preview {
    NavigationStack {
        SignUpView()
    }
    .environment(AuthViewModel.preview())
}
