//
//  PublicProfileView.swift
//  Huwa
//
//

import SwiftUI

struct PublicProfileView: View {
    let user: AppUser
    var viewModel: SocialViewModel
    @Environment(AuthViewModel.self) private var auth

    var current: AppUser {
        viewModel.user(id: user.id) ?? user
    }

    var followerCount: Int {
        viewModel.users.filter { $0.followingIds.contains(user.id) }.count
    }

    var isFollowing: Bool {
        auth.profile?.followingIds.contains(user.id) ?? false
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.spacingM) {
                AvatarView(initials: String(user.firstName.prefix(1) + user.lastName.prefix(1)), size: 96)
                Text(user.firstName + " " + user.lastName)
                    .font(.title.bold())
                    .foregroundStyle(Theme.ink)
                Text(user.homeArea)
                    .foregroundStyle(Theme.ink2)
                StatusBadge(text: "\(user.points) pts", color: .white, background: Theme.brown)
                if !user.bio.isEmpty {
                    Text(user.bio)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Theme.ink2)
                }

                HStack {
                    stat("\(viewModel.publicExperiences.count)", "Experiences")
                    stat("\(followerCount)", "Followers")
                    stat("\(current.followingIds.count)", "Following")
                }
                .huwaCard()

                if user.id != auth.profile?.id {
                    Button(isFollowing ? "Following" : "Follow", systemImage: isFollowing ? "checkmark" : "person.badge.plus") {
                        toggleFollow()
                    }
                    .buttonStyle(.huwa(isFollowing ? .outline : .primary))
                }

                if user.isProfilePublic {
                    SectionHeader(title: "Public experiences")
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 150))], spacing: Theme.spacingS) {
                        ForEach(viewModel.publicExperiences) { entry in
                            VStack(alignment: .leading, spacing: 4) {
                                RemoteImage(urlString: entry.photoURLs.first, symbol: Category.all.first { $0.name == entry.category }?.symbol ?? "star", height: 110)
                                    .clipShape(.rect(cornerRadius: Theme.smallCornerRadius))
                                Text(entry.title)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(Theme.ink)
                                    .lineLimit(1)
                            }
                        }
                    }
                } else {
                    ContentUnavailableView("This profile is private", systemImage: "lock")
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.loadPublicExperiences(of: user) }
        .errorAlert(Binding(get: { viewModel.errorMessage }, set: { viewModel.errorMessage = $0 }))
    }

    func stat(_ value: String, _ title: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.title3.bold())
                .foregroundStyle(Theme.ink)
            Text(title)
                .font(.caption)
                .foregroundStyle(Theme.ink2)
        }
        .frame(maxWidth: .infinity)
    }

    func toggleFollow() {
        do {
            try viewModel.toggleFollow(user, auth: auth)
        } catch {
            viewModel.errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    NavigationStack {
        PublicProfileView(user: SampleData.jamal, viewModel: .preview)
    }
    .environment(AuthViewModel.preview(0))
}
