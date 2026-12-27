
import SwiftUI

struct ProviderReviewsView: View {
    @Environment(AuthViewModel.self) private var auth
    @State var viewModel = ProviderViewModel()
    @State private var filter = 0            // 0 needs reply, 1 all, 2 low ratings
    @State private var replyingTo: Review?
    @State private var replyText = ""

    var needsReply: [Review] { viewModel.myReviews.filter { $0.providerReply == nil } }

    var shownReviews: [Review] {
        switch filter {
        case 0: return needsReply
        case 2: return viewModel.myReviews.filter { $0.rating <= 3 }
        default: return viewModel.myReviews
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                HStack(spacing: Theme.spacingM) {
                    Text(viewModel.averageRating == 0 ? "–" : String(format: "%.1f", viewModel.averageRating))
                        .font(.system(size: 44, weight: .bold))
                        .foregroundStyle(Theme.ink)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(String(repeating: "★", count: Int(viewModel.averageRating.rounded())) + String(repeating: "☆", count: 5 - Int(viewModel.averageRating.rounded())))
                            .font(.subheadline)
                            .foregroundStyle(Theme.caramel)
                            .accessibilityLabel("\(Int(viewModel.averageRating.rounded())) of 5 stars")
                        Text("\(viewModel.myReviews.count) reviews · \(needsReply.count) need a reply")
                            .font(.footnote)
                            .foregroundStyle(Theme.ink2)
                    }
                }
                .huwaCard()

                Label("Replying publicly builds trust with explorers.", systemImage: "info.circle")
                    .font(.footnote)
                    .foregroundStyle(Theme.ink2)

                HStack(spacing: Theme.spacingS) {
                    ChipView(title: "Needs reply (\(needsReply.count))", isSelected: filter == 0) { filter = 0 }
                    ChipView(title: "All (\(viewModel.myReviews.count))", isSelected: filter == 1) { filter = 1 }
                    ChipView(title: "1–3 ★", isSelected: filter == 2) { filter = 2 }
                }

                if shownReviews.isEmpty {
                    ContentUnavailableView("Nothing here", systemImage: "star")
                }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 320), alignment: .top)], spacing: Theme.spacingM) {
                    ForEach(shownReviews) { review in
                        reviewCard(review)
                    }
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .navigationTitle("Reviews")
        .onAppear {
            if let id = auth.profile?.id {
                viewModel.startListening(providerId: id)
            }
        }
        .errorAlert($viewModel.errorMessage)
        .sheet(item: $replyingTo) { review in
            replySheet(review)
                .presentationDetents([.medium])
        }
    }

    func reviewCard(_ review: Review) -> some View {
        VStack(alignment: .leading, spacing: Theme.spacingS) {
            HStack(spacing: 12) {
                AvatarView(initials: String(review.userName.prefix(2)).uppercased(), size: 40)
                VStack(alignment: .leading, spacing: 2) {
                    Text(review.userName)
                        .font(.headline)
                    Text(viewModel.activityTitle(for: review.activityId) + " · " + review.date.formatted(.relative(presentation: .named)))
                        .font(.caption)
                        .foregroundStyle(Theme.ink2)
                }
                Spacer()
                Text(String(repeating: "★", count: review.rating) + String(repeating: "☆", count: 5 - review.rating))
                    .font(.caption)
                    .foregroundStyle(Theme.caramel)
                    .accessibilityLabel("\(review.rating) of 5 stars")
            }
            Text(review.comment)
                .font(.subheadline)
                .foregroundStyle(Theme.ink)
            if let reply = review.providerReply {
                Text("Your reply: " + reply)
                    .font(.footnote)
                    .padding(Theme.spacingS)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.sand, in: .rect(cornerRadius: Theme.smallCornerRadius))
            } else {
                Button("Reply", systemImage: "arrowshape.turn.up.left") {
                    replyText = ""
                    replyingTo = review
                }
                .buttonStyle(.huwa(.outline, fullWidth: false))
            }
        }
        .huwaCard()
        .overlay(RoundedRectangle(cornerRadius: Theme.cornerRadius).stroke(Theme.line))
    }

    func replySheet(_ review: Review) -> some View {
        VStack(alignment: .leading, spacing: Theme.spacingM) {
            Text("Reply to " + review.userName)
                .font(.title3.bold())
            Text("“" + review.comment + "”")
                .font(.footnote)
                .foregroundStyle(Theme.ink2)
                .lineLimit(2)
            TextField("Write a public reply…", text: $replyText, axis: .vertical)
                .lineLimit(3...6)
                .padding(14)
                .background(Theme.card, in: .rect(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.line))
            Text("Replies are public")
                .font(.caption)
                .foregroundStyle(Theme.ink3)
            Button("Post reply") {
                sendReply(to: review)
            }
            .buttonStyle(.huwa(.primary))
            .disabled(replyText.isEmpty)
        }
        .padding()
        .huwaScreenBackground()
    }

    func sendReply(to review: Review) {
        do {
            try viewModel.reply(replyText, to: review)
            replyingTo = nil
        } catch {
            viewModel.errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    NavigationStack {
        ProviderReviewsView(viewModel: .preview)
    }
    .environment(AuthViewModel.preview(3))
}
