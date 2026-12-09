import SwiftUI

struct EditProfileView: View {
    @Environment(AuthViewModel.self) private var auth
    @Environment(\.dismiss) private var dismiss
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var bio = ""
    @State private var homeArea = "Manama"
    @State private var interests: [String] = []
    @State private var radius = 10.0
    @State private var isPublic = true
    @State private var photoURL: String?
    @State private var errorMessage: String?

    let radiusOptions: [(String, Double)] = [("5 km", 5), ("10 km", 10), ("25 km", 25), ("All Bahrain", 60)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                PhotoUploadButton(imageURL: $photoURL, title: "Change photo")

                HStack(spacing: Theme.spacingS) {
                    HuwaTextField(title: "First name", text: $firstName)
                    HuwaTextField(title: "Last name", text: $lastName)
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text("Bio")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Theme.ink2)
                    TextField("A few words about you", text: $bio, axis: .vertical)
                        .lineLimit(3...5)
                        .padding(14)
                        .background(Theme.card, in: .rect(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.line))
                }

                LabeledContent("Home area") {
                    Picker("Home area", selection: $homeArea) {
                        ForEach(BahrainArea.all) { area in
                            Text(area.name).tag(area.name)
                        }
                    }
                }
                .huwaCard(padding: 12)

                SectionHeader(title: "Interests")
                Text("Recommendations on Discover use these. Pick at least 3.")
                    .font(.footnote)
                    .foregroundStyle(Theme.ink2)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), alignment: .leading)], alignment: .leading, spacing: 8) {
                    ForEach(Category.all) { category in
                        ChipView(title: category.name, systemImage: category.symbol, isSelected: interests.contains(category.name)) {
                            toggle(category.name)
                        }
                    }
                }

                SectionHeader(title: "Recommendation radius")
                HStack(spacing: Theme.spacingS) {
                    ForEach(radiusOptions, id: \.1) { option in
                        ChipView(title: option.0, isSelected: radius == option.1) {
                            radius = option.1
                        }
                    }
                }

                SectionHeader(title: "Privacy")
                Toggle("Show my profile and shared experiences to others", isOn: $isPublic)
                    .tint(Theme.brown)
                    .huwaCard()
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .navigationTitle("Edit profile")
        .navigationBarTitleDisplayMode(.inline)
        .errorAlert($errorMessage)
        .toolbar {
            Button("Save") {
                save()
            }
            .fontWeight(.semibold)
        }
        .onAppear {
            if let user = auth.profile {
                firstName = user.firstName
                lastName = user.lastName
                bio = user.bio
                homeArea = user.homeArea
                interests = user.interests
                radius = user.searchRadiusKm
                isPublic = user.isProfilePublic
                photoURL = user.photoURL
            }
        }
    }

    func toggle(_ name: String) {
        if let index = interests.firstIndex(of: name) {
            interests.remove(at: index)
        } else {
            interests.append(name)
        }
    }

    func save() {
        guard var user = auth.profile else { return }
        guard !firstName.isEmpty, !lastName.isEmpty else {
            errorMessage = "Please enter your first and last name."
            return
        }
        guard interests.count >= 3 else {
            errorMessage = "Pick at least 3 interests."
            return
        }
        user.firstName = firstName
        user.lastName = lastName
        user.bio = bio
        user.homeArea = homeArea
        user.interests = interests
        user.searchRadiusKm = radius
        user.isProfilePublic = isPublic
        user.photoURL = photoURL
        do {
            try auth.saveProfile(user)
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    NavigationStack {
        EditProfileView()
    }
    .environment(AuthViewModel.preview(0))
}
