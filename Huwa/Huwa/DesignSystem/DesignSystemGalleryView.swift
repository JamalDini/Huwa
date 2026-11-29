//
//  DesignSystemGalleryView.swift
//

import SwiftUI

struct DesignSystemGalleryView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var rating = 4
    @State private var category: String?
    @State private var search = ""
    @State private var agreed = false
    @State private var saved = false
    @State private var previewRole: UserRole = .explorer
    @State private var showTabs = false

    private let columns = [GridItem(.adaptive(minimum: 165), spacing: Theme.spacingM)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.spacingL) {
                    colours
                    buttons
                    fields
                    chipsAndBadges
                    progress
                    cards
                    tabBars
                }
                .padding(Theme.spacingM)
                .frame(maxWidth: 800)
                .frame(maxWidth: .infinity)
            }
            .huwaScreenBackground()
            .navigationTitle("Huwa Design System")
        }
    }

    private var colours: some View {
        VStack(alignment: .leading, spacing: Theme.spacingS) {
            SectionHeader(title: "Colours")
            HStack(spacing: Theme.spacingS) {
                colorBoxes(Theme.brown, "brown")
                colorBoxes(Theme.sand, "sand")
                colorBoxes(Theme.caramel, "caramel")
                colorBoxes(Theme.card, "card")
                colorBoxes(Theme.background, "background")
            }
            HStack(spacing: Theme.spacingS) {
                colorBoxes(Theme.ink, "ink")
                colorBoxes(Theme.ink2, "ink2")
                colorBoxes(Theme.ink3, "ink3")
                colorBoxes(Theme.success, "success")
                colorBoxes(Theme.warning, "warning")
                colorBoxes(Theme.error, "error")
            }
        }
    }

    private func colorBoxes(_ color: Color, _ name: String) -> some View {
        VStack(spacing: 4) {
            RoundedRectangle(cornerRadius: Theme.smallCornerRadius)
                .fill(color)
                .frame(height: 52)
                .overlay(RoundedRectangle(cornerRadius: Theme.smallCornerRadius).strokeBorder(Theme.line))
            Text(name).font(.caption2)
        }
        .frame(maxWidth: .infinity)
    }

    private var buttons: some View {
        VStack(alignment: .leading, spacing: Theme.spacingS) {
            SectionHeader(title: "Buttons")
            Button("Primary") {}.buttonStyle(.huwa(.primary))
            Button("Secondary") {}.buttonStyle(.huwa(.secondary))
            Button("Outline") {}.buttonStyle(.huwa(.outline))
            Button("Destructive", role: .destructive) {}.buttonStyle(.huwa(.destructive))
            HStack {
                Button("Disabled") {}.buttonStyle(.huwa(.primary, fullWidth: false)).disabled(true)
                Button {} label: { LoadingLabel(title: "Save", isLoading: true) }
                    .buttonStyle(.huwa(.primary, fullWidth: false))
                Spacer()
                IconCircleButton(systemImage: "bell", label: "Notifications") {}
                IconCircleButton(systemImage: "square.and.arrow.up", label: "Share") {}
            }
        }
    }

    private var fields: some View {
        VStack(alignment: .leading, spacing: Theme.spacingM) {
            SectionHeader(title: "Text fields")
            HuwaTextField(title: "Email", text: $email, prompt: "you@example.com", systemImage: "envelope")
            HuwaTextField(title: "Password", text: $password, prompt: "At least 8 characters",
                          systemImage: "lock", isSecure: true,
                          helperText: "At least 8 characters, including a number")
            HuwaTextField(title: "Confirm password", text: $password, prompt: "Re-enter password",
                          systemImage: "lock", isSecure: true, errorMessage: "Passwords do not match")
            SearchBar(text: $search) {}
            Checkbox(isOn: $agreed, label: "I agree to the Terms of Use and Privacy Policy.")
        }
    }

    private var chipsAndBadges: some View {
        VStack(alignment: .leading, spacing: Theme.spacingS) {
            SectionHeader(title: "Chips, badges, rating")
            CategoryChipBar(selection: $category)
            HStack {
                StatusBadge(text: "Arts & Crafts", color: Theme.ink, background: Theme.sand)
                StatusBadge(text: "Beginner", color: Theme.warning, background: Theme.warningBackground)
                StatusBadge(text: "Verified", color: Theme.success, background: Theme.successBackground)
            }
            HStack {
                StatusBadge(text: "Rejected", color: Theme.error, background: Theme.errorBackground)
                AvatarView(initials: "SA")
            }
            StarRating(rating: $rating)
            RatingLabel(rating: 4.8, count: 126)
        }
    }

    /// One example activity, only to show the card designs.
    private let example = Activity(title: "Beginner Pottery Workshop", summary: "", category: "Arts & Crafts", symbol: "paintpalette", difficulty: .beginner, providerId: UUID(), providerName: "Clay Studio Bahrain", price: 15, durationMinutes: 120, capacity: 8, minimumAge: 12, area: "Adliya", address: "", latitude: 26.21, longitude: 50.59, imageURL: nil, included: [], rating: 4.8, reviewCount: 126, status: .approved, adminNote: nil)

    private var progress: some View {
        VStack(alignment: .leading, spacing: Theme.spacingM) {
            SectionHeader(title: "Progress and tiles")
            StepProgress(step: 1, total: 2, title: "Your details")
            ProgressBar(value: 0.5)
            HStack(spacing: Theme.spacingS) {
                InfoTile(systemImage: "clock", title: "Duration", value: "2 hours")
                InfoTile(systemImage: "person.2", title: "Group size", value: "Max 8 people")
            }
        }
    }

    private var cards: some View {
        VStack(alignment: .leading, spacing: Theme.spacingS) {
            SectionHeader(title: "Cards and rows", actionTitle: "See all") {}
            LazyVGrid(columns: columns, spacing: Theme.spacingM) {
                ActivityCard(activity: example, distanceText: "3.2 km", isSaved: saved) { saved.toggle() }
                ActivityCard(activity: example)
            }
            ActivityRow(activity: example)
                .huwaCard()
            PriceBar(price: 15, buttonTitle: "Check availability") {}
                .clipShape(.rect(cornerRadius: Theme.cornerRadius))
        }
    }

    private var tabBars: some View {
        VStack(alignment: .leading, spacing: Theme.spacingS) {
            SectionHeader(title: "Tab bars")
            Picker("Role", selection: $previewRole) {
                ForEach(UserRole.allCases, id: \.self) { role in
                    Text(role.rawValue)
                }
            }
            .pickerStyle(.menu)
            Button("Show tab bar") { showTabs = true }
                .buttonStyle(.huwa(.secondary))
        }
        .fullScreenCover(isPresented: $showTabs) {
            RoleTabView(role: previewRole)
                .overlay(alignment: .topTrailing) {
                    Button("Close") { showTabs = false }
                        .buttonStyle(.huwa(.secondary, fullWidth: false))
                        .padding()
                }
        }
    }
}

#Preview {
    DesignSystemGalleryView()
}
