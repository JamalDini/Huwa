
import SwiftUI

struct RoleRequestView: View {
    @Environment(AuthViewModel.self) private var auth
    @State var viewModel = AccountViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var role = UserRole.host
    @State private var displayName = ""
    @State private var details = ""
    @State private var isSubmitted = false
    @State private var errorMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                Text("Share your passion with Bahrain")
                    .font(.title2.bold())
                    .foregroundStyle(Theme.ink)
                Text("Choose a role. An admin checks every application to keep Huwa safe.")
                    .foregroundStyle(Theme.ink2)

                roleCard(.host, icon: "person.3", text: "Organise free community events like clean-ups, meetups and walks.")
                roleCard(.provider, icon: "storefront", text: "Run a business? List paid activities, manage sessions and bookings.")

                HuwaTextField(title: role == .host ? "Host name" : "Business name", text: $displayName, prompt: role == .host ? "e.g. Ahmed's Green Beaches" : "e.g. Clay Studio Bahrain")
                VStack(alignment: .leading, spacing: 6) {
                    Text(role == .host ? "What will you host?" : "What will you offer?")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Theme.ink2)
                    TextField("Tell the admin about you", text: $details, axis: .vertical)
                        .lineLimit(3...6)
                        .padding(14)
                        .background(Theme.card, in: .rect(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.line))
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("What happens next")
                        .font(.headline)
                    step(1, "An admin reviews your application (within 2 working days).")
                    step(2, "You get a notification with the decision.")
                    step(3, "If approved, your account opens the " + role.rawValue + " tabs.")
                }
                .huwaCard()
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .safeAreaInset(edge: .bottom) {
            Button("Submit application") {
                send()
            }
            .buttonStyle(.huwa(.primary))
            .padding()
            .background(Theme.card)
        }
        .navigationTitle("Apply for a role")
        .navigationBarTitleDisplayMode(.inline)
        .errorAlert($errorMessage)
        .alert("Application sent", isPresented: $isSubmitted) {
            Button("OK") { dismiss() }
        } message: {
            Text("We'll notify you when an admin decides.")
        }
    }

    func roleCard(_ value: UserRole, icon: String, text: String) -> some View {
        let isOn = role == value
        return Button {
            role = value
        } label: {
            HStack(alignment: .top, spacing: 12) {
                CategoryIcon(symbol: icon, size: 44)
                VStack(alignment: .leading, spacing: 4) {
                    Text(value.rawValue)
                        .font(.headline)
                        .foregroundStyle(Theme.ink)
                    Text(text)
                        .font(.footnote)
                        .foregroundStyle(Theme.ink2)
                        .multilineTextAlignment(.leading)
                }
                Spacer()
                Image(systemName: isOn ? "smallcircle.filled.circle" : "circle")
                    .foregroundStyle(isOn ? Theme.brown : Theme.ink3)
            }
            .huwaCard()
            .overlay {
                RoundedRectangle(cornerRadius: Theme.cornerRadius)
                    .stroke(isOn ? Theme.brown : Theme.line, lineWidth: isOn ? 2 : 1)
            }
        }
        .buttonStyle(.plain)
    }

    func step(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text("\(number)")
                .font(.caption.bold())
                .foregroundStyle(.white)
                .frame(width: 22, height: 22)
                .background(Theme.caramel, in: .circle)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(Theme.ink)
        }
    }

    func send() {
        guard let user = auth.profile else { return }
        if displayName.isEmpty || details.count < 10 {
            errorMessage = "Add a name and at least 10 characters about you."
            return
        }
        Task {
            do {
                try await viewModel.requestRole(role, displayName: displayName, details: details, user: user)
                isSubmitted = true
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}

#Preview {
    NavigationStack {
        RoleRequestView(viewModel: .preview)
    }
    .environment(AuthViewModel.preview(0))
}
