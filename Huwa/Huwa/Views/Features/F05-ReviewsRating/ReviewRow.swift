//
//  ReviewRow.swift
//  Huwa
//
//  One review card (Figma: Reviews).
//

import SwiftUI

struct ReviewRow: View {
    let review: Review
    var onHelpful: () -> Void
    var onReport: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacingS) {
            HStack(spacing: 10) {
                NavigationLink {
                    ProfileLoaderView(userId: review.userId)
                } label: {
                    HStack(spacing: 10) {
                        AvatarView(initials: String(review.userName.split(separator: " ").compactMap { $0.first }.prefix(2)), size: 40)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(review.userName)
                                .font(.headline)
                                .foregroundStyle(Theme.ink)
                            Text(review.date.formatted(.relative(presentation: .named)))
                                .font(.caption)
                                .foregroundStyle(Theme.ink3)
                        }
                    }
                }
                .buttonStyle(.plain)
                Spacer()
                Text(String(repeating: "★", count: review.rating) + String(repeating: "☆", count: 5 - review.rating))
                    .font(.caption)
                    .foregroundStyle(Theme.caramel)
                    .accessibilityLabel("\(review.rating) of 5 stars")
            }
            Label("Attended · verified", systemImage: "checkmark.seal.fill")
                .font(.caption)
                .foregroundStyle(Theme.success)
            Text(review.comment)
                .foregroundStyle(Theme.ink)
            if let photo = review.photoURLs.first {
                RemoteImage(urlString: photo, symbol: "photo", height: 140)
                    .clipShape(.rect(cornerRadius: Theme.smallCornerRadius))
            }
            if let reply = review.providerReply {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Reply from the provider")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.brown)
                    Text(reply)
                        .font(.footnote)
                        .foregroundStyle(Theme.ink)
                }
                .padding(Theme.spacingS)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.sand, in: .rect(cornerRadius: Theme.smallCornerRadius))
            }
            HStack {
                Button("Helpful (\(review.helpfulCount))", systemImage: "hand.thumbsup", action: onHelpful)
                    .foregroundStyle(Theme.ink2)
                Spacer()
                Button("Report", systemImage: "flag", action: onReport)
                    .foregroundStyle(Theme.ink3)
            }
            .font(.footnote)
            .buttonStyle(.borderless)
        }
    }
}

#Preview {
    ReviewRow(review: SampleData.potteryReview, onHelpful: {}, onReport: {})
        .huwaCard()
        .padding()
        .huwaScreenBackground()
}
