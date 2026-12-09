//
//  FeedView.swift
//  Huwa
//
//  Figma: Feed, Feed-Suggested
//

import SwiftUI

struct FeedView: View {
    @Environment(AuthViewModel.self) private var auth
    @State var viewModel = SocialViewModel()
    @State private var onlyFollowing = true

    var posts: [Post] {
        guard let me = auth.profile else { return [] }
        return viewModel.feed(for: me, onlyFollowing: onlyFollowing)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                HStack(spacing: Theme.spacingS) {
                    ChipView(title: "Following", isSelected: onlyFollowing) { onlyFollowing = true }
                    ChipView(title: "Suggested", isSelected: !onlyFollowing) { onlyFollowing = false }
                }
                if posts.isEmpty {
                    ContentUnavailableView("Nothing here yet", systemImage: "person.2", description: Text(onlyFollowing ? "Follow people to see their experiences." : "No posts yet."))
                }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 320), alignment: .top)], spacing: Theme.spacingM) {
                    ForEach(posts) { post in
                        postCard(post)
                    }
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .navigationTitle("Friends")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { viewModel.startListening() }
        .errorAlert($viewModel.errorMessage)
    }

    func postCard(_ post: Post) -> some View {
        VStack(alignment: .leading, spacing: Theme.spacingS) {
            HStack(spacing: 10) {
                let author = viewModel.user(id: post.authorId)
                NavigationLink {
                    if let author {
                        PublicProfileView(user: author, viewModel: viewModel)
                    }
                } label: {
                    AvatarView(initials: String(post.authorName.split(separator: " ").compactMap { $0.first }.prefix(2)), size: 40)
                }
                .disabled(author == nil)
                VStack(alignment: .leading, spacing: 2) {
                    Text(post.authorName)
                        .font(.headline)
                        .foregroundStyle(Theme.ink)
                    Text(post.date.formatted(.relative(presentation: .named)))
                        .font(.caption)
                        .foregroundStyle(Theme.ink3)
                }
            }
            if post.imageURL != nil {
                RemoteImage(urlString: post.imageURL, symbol: "photo", height: 200)
                    .clipShape(.rect(cornerRadius: Theme.smallCornerRadius))
            }
            Text(post.text)
                .foregroundStyle(Theme.ink)
            HStack(spacing: Theme.spacingM) {
                Button {
                    toggleLike(post)
                } label: {
                    Label("\(post.likedBy.count)", systemImage: isLiked(post) ? "heart.fill" : "heart")
                }
                .foregroundStyle(isLiked(post) ? Theme.error : Theme.ink2)
                Label("\(post.commentCount)", systemImage: "bubble.left")
                    .foregroundStyle(Theme.ink2)
            }
            .font(.subheadline)
            .buttonStyle(.borderless)
        }
        .huwaCard()
        .overlay(RoundedRectangle(cornerRadius: Theme.cornerRadius).stroke(Theme.line))
    }

    func isLiked(_ post: Post) -> Bool {
        guard let id = auth.profile?.id else { return false }
        return post.likedBy.contains(id)
    }

    func toggleLike(_ post: Post) {
        guard let me = auth.profile else { return }
        do {
            try viewModel.toggleLike(post, me: me)
        } catch {
            viewModel.errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    NavigationStack {
        FeedView(viewModel: .preview)
    }
    .environment(AuthViewModel.preview(0))
}
