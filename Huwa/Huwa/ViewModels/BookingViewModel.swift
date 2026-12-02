//
//  BookingViewModel.swift
//  Huwa
//
//  Sessions, bookings, booking and cancelling, saved in Firestore.
//

import Foundation
import Observation
import FirebaseFirestore
import FirebaseAnalytics

@Observable
class BookingViewModel {
    var sessions: [ActivitySession] = []     // sessions of one activity
    var myBookings: [Booking] = []           // the signed-in user's bookings
    var errorMessage: String?

    static let maxParticipants = 4
    static let bookingFee = 0.5               // BHD, added to paid bookings

    @ObservationIgnored var isPreview = false
    @ObservationIgnored private var listeners: [ListenerRegistration] = []
    private var db: Firestore { Firestore.firestore() }

    // MARK: Live updates

    func listenToSessions(activityId: String) {
        guard !isPreview else { return }
        listeners.append(db.collection("sessions")
            .whereField("activityId", isEqualTo: activityId)
            .addSnapshotListener { [weak self] snapshot, error in
                if let error {
                    self?.errorMessage = error.localizedDescription
                    return
                }
                self?.sessions = (snapshot?.documents ?? []).compactMap { try? $0.data(as: ActivitySession.self) }
            })
    }

    func listenToMyBookings(userId: String) {
        guard !isPreview else { return }
        listeners.append(db.collection("bookings")
            .whereField("userId", isEqualTo: userId)
            .addSnapshotListener { [weak self] snapshot, error in
                if let error {
                    self?.errorMessage = error.localizedDescription
                    return
                }
                self?.myBookings = (snapshot?.documents ?? []).compactMap { try? $0.data(as: Booking.self) }
            })
    }

    func stopListening() {
        listeners.forEach { $0.remove() }
        listeners = []
    }

    /// Upcoming sessions only, soonest first.
    var upcomingSessions: [ActivitySession] {
        sessions.filter { $0.date > Date() }.sorted { $0.date < $1.date }
    }

    /// The days that have upcoming sessions (for the date cards).
    var days: [Date] {
        let all = upcomingSessions.map { Calendar.current.startOfDay(for: $0.date) }
        return Array(Set(all)).sorted()
    }

    /// Sessions on one day, or all of them when no day is chosen.
    func sessions(on day: Date?) -> [ActivitySession] {
        guard let day else { return upcomingSessions }
        return upcomingSessions.filter { Calendar.current.isDate($0.date, inSameDayAs: day) }
    }

    func spotsLeft(_ session: ActivitySession) -> Int {
        max(0, session.capacity - session.bookedCount)
    }

    func spotsLeft(on day: Date) -> Int {
        sessions(on: day).reduce(0) { $0 + spotsLeft($1) }
    }

    /// Price × people, plus the booking fee when the activity is not free.
    func total(activity: Activity, participants: Int) -> Double {
        let price = activity.price * Double(participants)
        return activity.price == 0 ? 0 : price + Self.bookingFee
    }

    func hasBooked(_ session: ActivitySession) -> Bool {
        myBookings.contains { $0.sessionId == session.id && $0.status != .cancelled }
    }

    // MARK: Booking

    /// Saves the booking. If there are not enough seats it goes on the waitlist.
    func book(activity: Activity, session: ActivitySession, participants: Int, payment: PaymentMethod, user: AppUser) throws -> Booking {
        var current = session
        let spotsLeft = current.capacity - current.bookedCount
        let isFull = participants > spotsLeft

        let booking = Booking(activityId: activity.id, activityTitle: activity.title, sessionId: session.id, providerId: activity.providerId, userId: user.id, userName: user.firstName + " " + user.lastName, date: session.date, participants: participants, totalPrice: total(activity: activity, participants: participants), paymentMethod: activity.price == 0 ? .free : payment, status: isFull ? .waitlisted : .confirmed, reference: makeReference())

        guard !isPreview else { return booking }
        try db.collection("bookings").document(booking.id).setData(from: booking)
        if !isFull {
            current.bookedCount += participants
            try db.collection("sessions").document(current.id).setData(from: current)
        }

        Analytics.logEvent("book_activity", parameters: ["title": activity.title, "participants": participants, "waitlisted": isFull ? "yes" : "no"])
        NotificationService.send(to: user.id, kind: .booking, title: isFull ? "Added to the waitlist" : "Booking confirmed", message: activity.title + ", " + session.date.shortDateTimeText)
        NotificationService.send(to: activity.providerId, kind: .booking, title: "New booking", message: booking.userName + " booked " + activity.title)
        return booking
    }

    /// "HUWA-7K2Q9": 5 letters and numbers that are easy to read.
    func makeReference() -> String {
        let characters = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
        return "HUWA-" + String((0..<5).map { _ in characters.randomElement()! })
    }

    /// Loads one activity (the confirmation screen shows its address).
    func activity(id: String) async -> Activity? {
        guard !isPreview else { return SampleData.activities.first { $0.id == id } }
        return try? await db.collection("activities").document(id).getDocument(as: Activity.self)
    }

    // MARK: Cancelling (Task 2)

    /// Bookings can be cancelled up to 24 hours before.
    func canCancel(_ booking: Booking) -> Bool {
        (booking.status == .confirmed || booking.status == .waitlisted) && booking.date.timeIntervalSinceNow > 86_400
    }

    func cancel(_ booking: Booking) async throws {
        guard !isPreview else { return }
        var cancelled = booking
        cancelled.status = .cancelled
        try db.collection("bookings").document(booking.id).setData(from: cancelled)

        // give the seats back
        if booking.status == .confirmed {
            var session = try await db.collection("sessions").document(booking.sessionId).getDocument(as: ActivitySession.self)
            session.bookedCount = max(0, session.bookedCount - booking.participants)
            try db.collection("sessions").document(session.id).setData(from: session)
        }
        Analytics.logEvent("cancel_booking", parameters: ["title": booking.activityTitle])
        NotificationService.send(to: booking.userId, kind: .booking, title: "Booking cancelled", message: booking.activityTitle)
    }

    static var preview: BookingViewModel {
        let viewModel = BookingViewModel()
        viewModel.isPreview = true
        viewModel.sessions = SampleData.sessions.filter { $0.activityId == SampleData.pottery.id }
        viewModel.myBookings = SampleData.bookings.filter { $0.userId == SampleData.abbas.id }
        return viewModel
    }
}
