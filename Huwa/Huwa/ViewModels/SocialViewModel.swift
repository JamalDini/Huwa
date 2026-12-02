//
//  SocialViewModel.swift
//  Huwa
//
//  Sharing experiences, the community feed, likes, public profiles and following.
//

import Foundation
import Observation
import FirebaseFirestore
import FirebaseAnalytics

@Observable
class SocialViewModel {
    var posts: [Post] = []
    var users: [AppUser] = []                    // to show authors and respect private profiles
    var publicExperiences: [ExperienceEntry] = []
    var errorMessage: String?

    @ObservationIgnored var isPreview = false
    @ObservationIgnored private var listeners: [ListenerRegistration] = []
    private var db: Firestore { Firestore.firestore() }

    // MARK: Feed (Task 2)

    func startListening() {
        guard !isPreview, listeners.isEmpty else { return }
        listeners.append(db.collection("posts")
            .order(by: "date", descending: true)
            .addSnapshotListener { [weak self] snapshot, error in
                if let error {
                    self?.errorMessage = error.localizedDescription
                    return
                }
                self?.posts = (snapshot?.documents ?? []).compactMap { try? $0.data(as: Post.self) }
            })
        listeners.append(db.collection("users").addSnapshotListener { [weak self] snapshot, _ in
            self?.users = (snapshot?.documents ?? []).compactMap { try? $0.data(as: AppUser.self) }
        })
    }

    func user(id: String) -> AppUser? {
        users.first { $0.id == id }
    }

    /// Posts from public profiles (and always my own).
    func feed(for me: AppUser, onlyFollowing: Bool) -> [Post] {
        posts.filter { post in
            let isMine = post.authorId == me.id
            let isFollowed = me.followingIds.contains(post.authorId)
            if onlyFollowing && !isFollowed && !isMine { return false }
            return isMine || (user(id: post.authorId)?.isProfilePublic ?? false)
        }
    }

    func toggleLike(_ post: Post, me: AppUser) throws {
        guard !isPreview else { return }
        var changed = post
        if changed.likedBy.contains(me.id) {
            changed.likedBy.removeAll { $0 == me.id }
        } else {
            changed.likedBy.append(me.id)
            if post.authorId != me.id {
                NotificationService.send(to: post.authorId, kind: .social, title: "New like", message: me.firstName + " liked your post")
            }
        }
        try db.collection("posts").document(changed.id).setData(from: changed)
    }

    func toggleFollow(_ user: AppUser, auth: AuthViewModel) throws {
        guard var me = auth.profile else { return }
        if me.followingIds.contains(user.id) {
            me.followingIds.removeAll { $0 == user.id }
        } else {
            me.followingIds.append(user.id)
            if !isPreview {
                NotificationService.send(to: user.id, kind: .social, title: "New follower", message: me.firstName + " started following you")
            }
        }
        try auth.saveProfile(me)
    }

    func loadPublicExperiences(of user: AppUser) async {
        guard !isPreview else { return }
        let snapshot = try? await db.collection("experiences")
            .whereField("userId", isEqualTo: user.id)
            .whereField("isPublic", isEqualTo: true)
            .getDocuments()
        publicExperiences = (snapshot?.documents ?? []).compactMap { try? $0.data(as: ExperienceEntry.self) }
    }

    // MARK: Sharing (Task 1)

    /// Posts the experience to the feed and makes it public.
    func post(_ entry: ExperienceEntry, text: String, me: AppUser) throws {
        guard !isPreview else { return }
        let post = Post(authorId: me.id, authorName: me.firstName + " " + me.lastName, experienceId: entry.id, text: text, category: entry.category, imageURL: entry.photoURLs.first, likedBy: [], commentCount: 0, date: Date())
        try db.collection("posts").document(post.id).setData(from: post)

        var changed = entry
        changed.isPublic = true
        try db.collection("experiences").document(changed.id).setData(from: changed)
        Analytics.logEvent("post_to_feed", parameters: ["category": entry.category])
    }

    func logShare() {
        guard !isPreview else { return }
        Analytics.logEvent(AnalyticsEventShare, parameters: [AnalyticsParameterContentType: "experience"])
    }

    static var preview: SocialViewModel {
        let viewModel = SocialViewModel()
        viewModel.isPreview = true
        viewModel.posts = SampleData.posts
        viewModel.users = SampleData.users
        viewModel.publicExperiences = SampleData.experiences.filter { $0.isPublic }
        return viewModel
    }
}
