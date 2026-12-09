//
//  ReviewsViewModel.swift
//  Huwa
//
//  Reviews of one activity: list, write, edit, delete, helpful, report.
//

import Foundation
import Observation
import FirebaseFirestore
import FirebaseAnalytics

@Observable
class ReviewsViewModel {
    var reviews: [Review] = []          // visible reviews of this activity
    var canReview = false               // true after a completed booking
    var errorMessage: String?

    @ObservationIgnored var isPreview = false
    @ObservationIgnored private var listener: ListenerRegistration?
    private var db: Firestore { Firestore.firestore() }

    // MARK: Loading (Task 1)

    func startListening(activityId: String) {
        guard !isPreview, listener == nil else { return }
        listener = db.collection("reviews")
            .whereField("activityId", isEqualTo: activityId)
            .addSnapshotListener { [weak self] snapshot, error in
                if let error {
                    self?.errorMessage = error.localizedDescription
                    return
                }
                self?.reviews = (snapshot?.documents ?? [])
                    .compactMap { try? $0.data(as: Review.self) }
                    .filter { !$0.isHidden }
            }
    }

    func markHelpful(_ review: Review) throws {
        guard !isPreview else { return }
        var changed = review
        changed.helpfulCount += 1
        try db.collection("reviews").document(changed.id).setData(from: changed)
    }

    func report(_ review: Review, reason: String, activityTitle: String, reporterId: String) async throws {
        guard !isPreview else { return }
        let report = Report(targetType: .review, targetId: review.id, targetTitle: "Review on " + activityTitle, reason: reason, details: review.comment, reporterId: reporterId, status: .open)
        try db.collection("reports").document(report.id).setData(from: report)
        await NotificationService.notifyAdmins(title: "New report", message: reason + ": review on " + activityTitle)
    }

    // MARK: Writing (Task 2)

    // You can review only after you attended (completed booking).
    func checkCanReview(activityId: String, userId: String) async {
        guard !isPreview else { return }
        let snapshot = try? await db.collection("bookings")
            .whereField("userId", isEqualTo: userId)
            .whereField("activityId", isEqualTo: activityId)
            .getDocuments()
        canReview = (snapshot?.documents ?? [])
            .compactMap { try? $0.data(as: Booking.self) }
            .contains { $0.status == .completed }
    }

    func myReview(userId: String) -> Review? {
        reviews.first { $0.userId == userId }
    }

    // Adds a new review or replaces my old one (one review per person).
    func save(_ review: Review, activity: Activity, isNew: Bool) async throws {
        guard !isPreview else { return }
        try db.collection("reviews").document(review.id).setData(from: review)
        await ReviewsViewModel.updateRating(activityId: activity.id)
        if isNew {
            Analytics.logEvent("post_review", parameters: ["rating": review.rating])
            NotificationService.send(to: activity.providerId, kind: .review, title: "New review", message: "\(review.rating) stars: " + review.comment)
        }
    }

    func delete(_ review: Review) async throws {
        guard !isPreview else { return }
        try await db.collection("reviews").document(review.id).delete()
        await ReviewsViewModel.updateRating(activityId: review.activityId)
    }

    // Works out the average again and saves it on the activity. Hidden reviews do not count.
    // Mohammed's ReportsView also calls this after hiding a review.
    static func updateRating(activityId: String) async {
        let db = Firestore.firestore()
        guard let snapshot = try? await db.collection("reviews").whereField("activityId", isEqualTo: activityId).getDocuments() else { return }
        let list = snapshot.documents
            .compactMap { try? $0.data(as: Review.self) }
            .filter { !$0.isHidden }
        let average = list.isEmpty ? 0 : Double(list.map { $0.rating }.reduce(0, +)) / Double(list.count)
        try? await db.collection("activities").document(activityId).updateData([
            "rating": average,
            "reviewCount": list.count
        ])
    }

    static var preview: ReviewsViewModel {
        let viewModel = ReviewsViewModel()
        viewModel.isPreview = true
        viewModel.reviews = SampleData.reviews
        viewModel.canReview = true
        return viewModel
    }
}
