//
//  ReviewsView.swift
//  Huwa
//

import SwiftUI

enum ReviewSort: String, CaseIterable {
    case newest = "Newest"
    case highest = "Highest"
    case lowest = "Lowest"
    case helpful = "Most helpful"
}

struct ReviewsView: View {
    let activity: Activity
    @Environment(AuthViewModel.self) private var auth
    @State var viewModel = ReviewsViewModel()
    @State private var sort = ReviewSort.newest
    @State private var starFilter = 0          // 0 = all stars
    @State private var reviewToReport: Review?
    @State private var showWrite = false

    var list: [Review] {
        var result = viewModel.reviews
        if starFilter > 0 {
            result = result.filter { $0.rating == starFilter }
        }
        switch sort {
        case .newest: result.sort { $0.date > $1.date }
        case .highest: result.sort { $0.rating > $1.rating }
        case .lowest: result.sort { $0.rating < $1.rating }
        case .helpful: result.sort { $0.helpfulCount > $1.helpfulCount }
        }
        return result
    }

    @State private var reportReason = "Spam or advertising"
    @State private var otherReason = ""
    let reportReasons = ["Spam or advertising", "Offensive or hateful", "False or misleading", "Not about this activity", "Something else"]

    var body: some View {
        let count = viewModel.reviews.count
        let average = count == 0 ? 0 : Double(viewModel.reviews.map { $0.rating }.reduce(0, +)) / Double(count)
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                Text(activity.title)
                    .font(.subheadline)
                    .foregroundStyle(Theme.ink2)

                HStack(spacing: Theme.spacingM) {
                    VStack(spacing: 4) {
                        Text(count == 0 ? "–" : String(format: "%.1f", average))
                            .font(.system(size: 44, weight: .bold))
                            .foregroundStyle(Theme.ink)
                        Text(String(repeating: "★", count: Int(average.rounded())) + String(repeating: "☆", count: 5 - Int(average.rounded())))
                            .font(.caption)
                            .foregroundStyle(Theme.caramel)
                            .accessibilityLabel("\(Int(average.rounded())) of 5 stars")
                        Text("\(count) reviews")
                            .font(.caption)
                            .foregroundStyle(Theme.ink2)
                    }
                    VStack(spacing: 4) {
                        ForEach((1...5).reversed(), id: \.self) { star in
                            let amount = viewModel.reviews.filter { $0.rating == star }.count
                            Button {
                                starFilter = starFilter == star ? 0 : star
                            } label: {
                                HStack(spacing: 6) {
                                    Text("\(star)")
                                        .font(.caption)
                                        .foregroundStyle(starFilter == star ? Theme.brown : Theme.ink2)
                                    ProgressBar(value: count == 0 ? 0 : Double(amount) / Double(count))
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .huwaCard()

                if viewModel.canReview {
                    Button("Write a review", systemImage: "square.and.pencil") { showWrite = true }
                        .buttonStyle(.huwa(.primary))
                }

                HStack {
                    Menu {
                        Picker("Sort", selection: $sort) {
                            ForEach(ReviewSort.allCases, id: \.self) { Text($0.rawValue) }
                        }
                    } label: {
                        Label(sort.rawValue, systemImage: "arrow.up.arrow.down")
                            .font(.subheadline.weight(.medium))
                    }
                    Spacer()
                    if starFilter > 0 {
                        Button("Show all stars") { starFilter = 0 }
                            .font(.subheadline)
                    }
                }

                if list.isEmpty {
                    ContentUnavailableView("No reviews yet", systemImage: "star")
                }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 320), alignment: .top)], spacing: Theme.spacingM) {
                    ForEach(list) { review in
                        ReviewRow(review: review) {
                            markHelpful(review)
                        } onReport: {
                            reviewToReport = review
                        }
                        .huwaCard()
                        .overlay(RoundedRectangle(cornerRadius: Theme.cornerRadius).stroke(Theme.line))
                    }
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .navigationTitle("Reviews")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showWrite) {
            NavigationStack {
                WriteReviewView(activity: activity, viewModel: viewModel)
            }
        }
        .sheet(item: $reviewToReport) { _ in
            reportSheet
                .presentationDetents([.medium, .large])
        }
        .onAppear {
            viewModel.startListening(activityId: activity.id)
            if let id = auth.profile?.id {
                Task { await viewModel.checkCanReview(activityId: activity.id, userId: id) }
            }
        }
        .errorAlert($viewModel.errorMessage)
    }

    var reportSheet: some View {
        VStack(alignment: .leading, spacing: Theme.spacingM) {
            Text("Report this review")
                .font(.title3.bold())
            Text("Why are you reporting it?")
                .foregroundStyle(Theme.ink2)
            ForEach(reportReasons, id: \.self) { reason in
                Button {
                    reportReason = reason
                } label: {
                    HStack {
                        Image(systemName: reportReason == reason ? "smallcircle.filled.circle" : "circle")
                            .foregroundStyle(Theme.brown)
                        Text(reason)
                            .foregroundStyle(Theme.ink)
                        Spacer()
                    }
                }
                .buttonStyle(.plain)
            }
            if reportReason == "Something else" {
                TextField("Tell us what's wrong", text: $otherReason, axis: .vertical)
                    .lineLimit(3...5)
                    .padding(12)
                    .background(Theme.card, in: .rect(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.line))
            }
            Text("Reports are anonymous and reviewed by an admin.")
                .font(.caption)
                .foregroundStyle(Theme.ink2)
            Button("Submit report") {
                let text = otherReason.trimmingCharacters(in: .whitespacesAndNewlines)
                report(reportReason == "Something else" ? "Something else: " + text : reportReason)
            }
            .buttonStyle(.huwa(.primary))
            .disabled(reportReason == "Something else" && otherReason.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding()
        .huwaScreenBackground()
    }

    func markHelpful(_ review: Review) {
        do {
            try viewModel.markHelpful(review)
        } catch {
            viewModel.errorMessage = error.localizedDescription
        }
    }

    func report(_ reason: String) {
        guard let review = reviewToReport, let user = auth.profile else { return }
        Task {
            do {
                try await viewModel.report(review, reason: reason, activityTitle: activity.title, reporterId: user.id)
                reviewToReport = nil
                otherReason = ""
            } catch {
                viewModel.errorMessage = error.localizedDescription
            }
        }
    }
}

#Preview {
    NavigationStack {
        ReviewsView(activity: SampleData.kayak, viewModel: .preview)
    }
    .environment(AuthViewModel.preview(0))
}
