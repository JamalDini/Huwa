import Foundation
import Observation
import FirebaseFirestore
import FirebaseAnalytics

@Observable
class ProviderViewModel {
    var myActivities: [Activity] = []
    var myBookings: [Booking] = []
    var allReviews: [Review] = []
    var sessions: [ActivitySession] = []
    var errorMessage: String?

    @ObservationIgnored var isPreview = false
    @ObservationIgnored private var listeners: [ListenerRegistration] = []
    @ObservationIgnored private var sessionsListener: ListenerRegistration?
    private var db: Firestore { Firestore.firestore() }


    func startListening(providerId: String) {
        guard !isPreview, listeners.isEmpty else { return }
        listeners.append(db.collection("activities").whereField("providerId", isEqualTo: providerId)
            .addSnapshotListener { [weak self] snapshot, error in
                if let error {
                    self?.errorMessage = error.localizedDescription
                    return
                }
                self?.myActivities = (snapshot?.documents ?? []).compactMap { try? $0.data(as: Activity.self) }
            })
        listeners.append(db.collection("bookings").whereField("providerId", isEqualTo: providerId)
            .addSnapshotListener { [weak self] snapshot, _ in
                self?.myBookings = (snapshot?.documents ?? []).compactMap { try? $0.data(as: Booking.self) }
            })
        listeners.append(db.collection("reviews").addSnapshotListener { [weak self] snapshot, _ in
            self?.allReviews = (snapshot?.documents ?? []).compactMap { try? $0.data(as: Review.self) }
        })
    }

    func listenToSessions(activityId: String) {
        guard !isPreview else { return }
        sessionsListener?.remove()
        sessionsListener = db.collection("sessions").whereField("activityId", isEqualTo: activityId)
            .addSnapshotListener { [weak self] snapshot, _ in
                self?.sessions = (snapshot?.documents ?? [])
                    .compactMap { try? $0.data(as: ActivitySession.self) }
                    .sorted { $0.date < $1.date }
            }
    }


    var upcomingBookings: [Booking] {
        myBookings.filter { $0.date > Date() && $0.status == .confirmed }.sorted { $0.date < $1.date }
    }

    var averageRating: Double {
        let rated = myActivities.filter { $0.reviewCount > 0 }
        if rated.isEmpty { return 0 }
        return rated.map { $0.rating }.reduce(0, +) / Double(rated.count)
    }

    func save(_ activity: Activity) async throws {
        guard !isPreview else { return }
        try db.collection("activities").document(activity.id).setData(from: activity)
        Analytics.logEvent("listing_submitted", parameters: ["category": activity.category])
        await NotificationService.notifyAdmins(title: "Listing to review", message: activity.title)
    }

    /// Pause, resume or withdraw a listing (no admin review needed).
    func setListingStatus(_ activity: Activity, to status: ApprovalStatus) throws {
        guard !isPreview else { return }
        var changed = activity
        changed.status = status
        try db.collection("activities").document(changed.id).setData(from: changed)
    }

    var bookingsThisMonth: [Booking] {
        myBookings.filter { $0.status != .cancelled && Calendar.current.isDate($0.date, equalTo: Date(), toGranularity: .month) }
    }

    var revenueThisMonth: Double {
        bookingsThisMonth.reduce(0) { $0 + $1.totalPrice }
    }

    /// Bookings in each of the last 6 weeks, for the chart.
    var bookingsPerWeek: [(week: String, count: Int)] {
        (0..<6).reversed().map { weeksAgo in
            let end = Date().addingTimeInterval(Double(-weeksAgo) * 7 * 86_400)
            let start = end.addingTimeInterval(-7 * 86_400)
            let count = myBookings.filter { $0.status != .cancelled && $0.date > start && $0.date <= end }.count
            return (week: "W\(6 - weeksAgo)", count: count)
        }
    }

    var attentionItems: [String] {
        var items: [String] = []
        let rejected = myActivities.filter { $0.status == .rejected }.count
        let pending = myActivities.filter { $0.status == .pending }.count
        let noReply = myReviews.filter { $0.providerReply == nil }.count
        if rejected > 0 { items.append("\(rejected) listing(s) rejected: see the admin's reason") }
        if pending > 0 { items.append("\(pending) listing(s) waiting for approval") }
        if noReply > 0 { items.append("\(noReply) review(s) without a reply") }
        return items
    }

    func addSession(activityId: String, date: Date, capacity: Int) throws {
        guard !isPreview else { return }
        let session = ActivitySession(activityId: activityId, date: date, capacity: capacity, bookedCount: 0)
        try db.collection("sessions").document(session.id).setData(from: session)
    }

    func setStatus(_ booking: Booking, to status: BookingStatus) async throws {
        guard !isPreview else { return }
        var changed = booking
        changed.status = status
        try db.collection("bookings").document(changed.id).setData(from: changed)

        if status == .cancelled && booking.status == .confirmed {
            var session = try await db.collection("sessions").document(booking.sessionId).getDocument(as: ActivitySession.self)
            session.bookedCount = max(0, session.bookedCount - booking.participants)
            try db.collection("sessions").document(session.id).setData(from: session)
        }
        NotificationService.send(to: booking.userId, kind: .booking, title: "Booking " + status.rawValue.lowercased(), message: booking.activityTitle)
    }

    var myReviews: [Review] {
        let ids = myActivities.map { $0.id }
        return allReviews.filter { ids.contains($0.activityId) && !$0.isHidden }
    }

    func reply(_ text: String, to review: Review) throws {
        guard !isPreview else { return }
        var changed = review
        changed.providerReply = text
        try db.collection("reviews").document(changed.id).setData(from: changed)
        NotificationService.send(to: review.userId, kind: .review, title: "The provider replied", message: text)
    }

    func activityTitle(for id: String) -> String {
        myActivities.first { $0.id == id }?.title ?? ""
    }

    static var preview: ProviderViewModel {
        let viewModel = ProviderViewModel()
        viewModel.isPreview = true
        viewModel.myActivities = SampleData.activities
        viewModel.myBookings = SampleData.bookings
        viewModel.allReviews = SampleData.reviews
        viewModel.sessions = SampleData.sessions.filter { $0.activityId == SampleData.pottery.id }
        return viewModel
    }
}
