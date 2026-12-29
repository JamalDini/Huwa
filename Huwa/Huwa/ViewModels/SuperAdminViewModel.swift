//
//  SuperAdminViewModel.swift
//  Huwa
//

import Foundation
import Observation
import FirebaseFirestore
import FirebaseAnalytics

@Observable
class SuperAdminViewModel {
    var liveActivities: [Activity] = []
    var liveEvents: [CommunityEvent] = []
    var upcomingBookings: [Booking] = []
    var fullLog: [AdminAction] = []
    var errorMessage: String?

    @ObservationIgnored var isPreview = ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1"
    @ObservationIgnored private var listeners: [ListenerRegistration] = []
    private var db: Firestore { Firestore.firestore() }

    func startListening() {
        guard !isPreview, listeners.isEmpty else { return }
        listeners.append(db.collection("activities").whereField("status", isEqualTo: ApprovalStatus.approved.rawValue)
            .addSnapshotListener { [weak self] snapshot, _ in
                self?.liveActivities = (snapshot?.documents ?? []).compactMap { try? $0.data(as: Activity.self) }
                    .sorted { $0.title < $1.title }
            })
        listeners.append(db.collection("events").whereField("status", isEqualTo: ApprovalStatus.approved.rawValue)
            .addSnapshotListener { [weak self] snapshot, _ in
                self?.liveEvents = (snapshot?.documents ?? []).compactMap { try? $0.data(as: CommunityEvent.self) }
                    .sorted { $0.date < $1.date }
            })
        listeners.append(db.collection("bookings").whereField("status", isEqualTo: BookingStatus.confirmed.rawValue)
            .addSnapshotListener { [weak self] snapshot, _ in
                self?.upcomingBookings = (snapshot?.documents ?? []).compactMap { try? $0.data(as: Booking.self) }
                    .filter { $0.date > Date() }
                    .sorted { $0.date < $1.date }
            })
        listeners.append(db.collection("adminLog").order(by: "date", descending: true).limit(to: 200)
            .addSnapshotListener { [weak self] snapshot, _ in
                self?.fullLog = (snapshot?.documents ?? []).compactMap { try? $0.data(as: AdminAction.self) }
            })
    }

    func stopListening() {
        listeners.forEach { $0.remove() }
        listeners = []
    }

    // Every super admin action is saved in the admin log too.
    private func log(_ text: String, admin: AppUser) throws {
        let action = AdminAction(adminName: admin.firstName, text: text, date: Date())
        try db.collection("adminLog").document(action.id).setData(from: action)
        Analytics.logEvent("super_admin_action", parameters: ["action": text])
    }

    // Sends a notification to every user, or only to one role. Returns how many got it.
    func broadcast(title: String, message: String, to role: UserRole?, admin: AppUser) async throws -> Int {
        guard !isPreview, admin.isSuper else { return 0 }
        var query: Query = db.collection("users")
        if let role {
            query = query.whereField("role", isEqualTo: role.rawValue)
        }
        let snapshot = try await query.getDocuments()
        for document in snapshot.documents {
            NotificationService.send(to: document.documentID, kind: .approval, title: title, message: message)
        }
        try log("Sent announcement \"" + title + "\" to " + (role?.rawValue ?? "everyone"), admin: admin)
        return snapshot.documents.count
    }

    // The names of the admins who appear in the log (for the filter).
    var adminNames: [String] {
        Array(Set(fullLog.map { $0.adminName })).sorted()
    }

    // Hides a live listing. It goes back to the provider as Rejected with the reason,
    // so they can fix it and send it for review again.
    func unpublish(_ activity: Activity, reason: String, admin: AppUser) throws {
        guard !isPreview, admin.isSuper else { return }
        var changed = activity
        changed.status = .rejected
        changed.adminNote = "Unpublished: " + reason
        try db.collection("activities").document(changed.id).setData(from: changed)
        NotificationService.send(to: activity.providerId, kind: .approval, title: "Listing unpublished", message: activity.title + ": " + reason)
        try log("Unpublished " + activity.title, admin: admin)
    }

    func unpublish(_ event: CommunityEvent, reason: String, admin: AppUser) throws {
        guard !isPreview, admin.isSuper else { return }
        var changed = event
        changed.status = .rejected
        try db.collection("events").document(changed.id).setData(from: changed)
        NotificationService.send(to: event.hostId, kind: .approval, title: "Event unpublished", message: event.title + ": " + reason)
        for id in event.attendeeIds {
            NotificationService.send(to: id, kind: .event, title: "Event cancelled", message: event.title)
        }
        try log("Unpublished event " + event.title, admin: admin)
    }

    func setVerified(_ user: AppUser, _ verified: Bool, admin: AppUser) throws {
        guard !isPreview, admin.isSuper else { return }
        var changed = user
        changed.isVerified = verified
        try db.collection("users").document(changed.id).setData(from: changed)
        if verified {
            NotificationService.send(to: user.id, kind: .approval, title: "You're verified", message: "A ✓ now shows next to your name.")
        }
        try log((verified ? "Verified " : "Removed verified from ") + user.email, admin: admin)
    }

    // Adds or removes points (never below 0), with the reason in the log.
    func adjustPoints(_ user: AppUser, by amount: Int, reason: String, admin: AppUser) throws {
        guard !isPreview, admin.isSuper, amount != 0 else { return }
        var changed = user
        changed.points = max(0, user.points + amount)
        try db.collection("users").document(changed.id).setData(from: changed)
        let sign = amount > 0 ? "+" : ""
        NotificationService.send(to: user.id, kind: .badge, title: "Points updated: " + sign + "\(amount)", message: reason)
        try log("Points " + sign + "\(amount) for " + user.email + " (" + reason + ")", admin: admin)
    }

    // Cancels the booking, gives the seats back and tells the user and the provider.
    func cancel(_ booking: Booking, reason: String, admin: AppUser) async throws {
        guard !isPreview, admin.isSuper else { return }
        var changed = booking
        changed.status = .cancelled
        try db.collection("bookings").document(changed.id).setData(from: changed)
        if var session = try? await db.collection("sessions").document(booking.sessionId).getDocument(as: ActivitySession.self) {
            session.bookedCount = max(0, session.bookedCount - booking.participants)
            try db.collection("sessions").document(session.id).setData(from: session)
        }
        NotificationService.send(to: booking.userId, kind: .booking, title: "Booking cancelled by Huwa", message: booking.activityTitle + ": " + reason)
        NotificationService.send(to: booking.providerId, kind: .booking, title: "Booking cancelled by Huwa", message: booking.userName + " · " + booking.activityTitle)
        try log("Cancelled booking " + booking.reference + " (" + reason + ")", admin: admin)
    }
}


