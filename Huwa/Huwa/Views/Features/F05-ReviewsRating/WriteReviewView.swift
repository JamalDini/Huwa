//
//  WriteReviewView.swift
//  Huwa
//

import SwiftUI

struct WriteReviewView: View {
    let activity: Activity
    var viewModel: ReviewsViewModel
    @Environment(AuthViewModel.self) private var auth
    @Environment(\.dismiss) private var dismiss
    @State private var rating = 0
    @State private var comment = ""
    @State private var errorMessage: String?
    @State private var photoURL: String?

    var existing: Review? {
        viewModel.myReview(userId: auth.profile?.id ?? "")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(activity.title)
                        .font(.headline)
                        .foregroundStyle(Theme.ink)
                    Text(activity.providerName + " · " + activity.area)
                        .font(.footnote)
                        .foregroundStyle(Theme.ink2)
                }
                .huwaCard()

                VStack(spacing: Theme.spacingS) {
                    Text("How was it?")
                        .font(.title2.bold())
                    StarRating(rating: $rating, size: 40)
                    Text("Tap a star to rate")
                        .font(.caption)
                        .foregroundStyle(Theme.ink2)
                }
                .frame(maxWidth: .infinity)

                Text("Your review")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Theme.ink2)
                TextField("What did you enjoy? What could be better?", text: $comment, axis: .vertical)
                    .lineLimit(5...10)
                    .padding(14)
                    .background(Theme.card, in: .rect(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.line))
                Text("\(comment.count)/500 characters")
                    .font(.caption)
                    .foregroundStyle(Theme.ink3)

                PhotoUploadButton(imageURL: $photoURL)

                if let existing {
                    Button("Delete my review", role: .destructive) {
                        Task {
                            try? await viewModel.delete(existing)
                            dismiss()
                        }
                    }
                    .buttonStyle(.huwa(.outline))
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .safeAreaInset(edge: .bottom) {
            Button("Post review") { post() }
                .buttonStyle(.huwa(.primary))
                .padding()
                .background(Theme.card)
        }
        .navigationTitle(existing == nil ? "Write a review" : "Edit review")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
        }
        .errorAlert($errorMessage)
        .onAppear {
            if let existing {
                rating = existing.rating
                comment = existing.comment
                photoURL = existing.photoURLs.first
            }
        }
    }

    func post() {
        guard let user = auth.profile else { return }
        if rating < 1 || rating > 5 {
            errorMessage = "Choose 1 to 5 stars."
        } else if comment.count < 10 || comment.count > 500 {
            errorMessage = "Write between 10 and 500 characters."
        } else {
            var review = existing ?? Review(activityId: activity.id, userId: user.id, userName: user.firstName + " " + user.lastName, rating: 0, comment: "", photoURLs: [], providerReply: nil, helpfulCount: 0, isHidden: false, date: Date())
            review.rating = rating
            review.comment = comment
            review.photoURLs = photoURL.map { [$0] } ?? []
            review.date = Date()
            let isNew = existing == nil
            Task {
                do {
                    try await viewModel.save(review, activity: activity, isNew: isNew)
                    dismiss()
                } catch {
                    errorMessage = error.localizedDescription
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        WriteReviewView(activity: SampleData.kayak, viewModel: .preview)
    }
    .environment(AuthViewModel.preview(0))
}
