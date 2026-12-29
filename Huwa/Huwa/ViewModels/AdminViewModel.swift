//
//  AdminViewModel.swift
//

import Foundation
import Observation
import FirebaseFirestore
import FirebaseAnalytics

@Observable
class AdminViewModel {
    var pendingActivities: [Activity] = []
    var pendingEvents: [CommunityEvent] = []
    var pendingApplications: [RoleApplication] = []
    var openReports: [Report] = []
    var users: [AppUser] = []
    var adminLog: [AdminAction] = []
    var errorMessage: String?

    @ObservationIgnored var isPreview = false
    @ObservationIgnored private var listeners: [ListenerRegistration] = []
    private var db: Firestore { Firestore.firestore() }

    func startListening() {
        guard !isPreview, listeners.isEmpty else { return }
        listeners.append(db.collection("activities").whereField("status", isEqualTo: ApprovalStatus.pending.rawValue)
            .addSnapshotListener { [weak self] snapshot, _ in
                self?.pendingActivities = (snapshot?.documents ?? []).compactMap { try? $0.data(as: Activity.self) }
            })
        listeners.append(db.collection("events").whereField("status", isEqualTo: ApprovalStatus.pending.rawValue)
            .addSnapshotListener { [weak self] snapshot, _ in
                self?.pendingEvents = (snapshot?.documents ?? []).compactMap { try? $0.data(as: CommunityEvent.self) }
            })
        listeners.append(db.collection("roleApplications").whereField("status", isEqualTo: ApprovalStatus.pending.rawValue)
            .addSnapshotListener { [weak self] snapshot, _ in
                self?.pendingApplications = (snapshot?.documents ?? []).compactMap { try? $0.data(as: RoleApplication.self) }
            })
        listeners.append(db.collection("reports").whereField("status", isEqualTo: ReportStatus.open.rawValue)
            .addSnapshotListener { [weak self] snapshot, _ in
                self?.openReports = (snapshot?.documents ?? []).compactMap { try? $0.data(as: Report.self) }
            })
        listeners.append(db.collection("users").addSnapshotListener { [weak self] snapshot, _ in
            self?.users = (snapshot?.documents ?? []).compactMap { try? $0.data(as: AppUser.self) }
        })
        listeners.append(db.collection("adminLog").order(by: "date", descending: true).limit(to: 10)
            .addSnapshotListener { [weak self] snapshot, _ in
                self?.adminLog = (snapshot?.documents ?? []).compactMap { try? $0.data(as: AdminAction.self) }
            })
    }

    // Keeps a record of every admin action.
    func log(_ text: String, admin: AppUser) throws {
        let action = AdminAction(adminName: admin.firstName, text: text, date: Date())
        try db.collection("adminLog").document(action.id).setData(from: action)
        Analytics.logEvent("admin_action", parameters: ["action": text])
    }

    func review(activity: Activity, approve: Bool, note: String?, admin: AppUser) throws {
        guard !isPreview else { return }
        var changed = activity
        changed.status = approve ? .approved : .rejected
        changed.adminNote = note
        try db.collection("activities").document(changed.id).setData(from: changed)
        NotificationService.send(to: activity.providerId, kind: .approval, title: approve ? "Listing approved" : "Listing rejected", message: activity.title + (note.map { ": " + $0 } ?? ""))
        try log((approve ? "Approved " : "Rejected ") + activity.title, admin: admin)
    }

    func review(event: CommunityEvent, approve: Bool, note: String?, admin: AppUser) throws {
        guard !isPreview else { return }
        var changed = event
        changed.status = approve ? .approved : .rejected
        try db.collection("events").document(changed.id).setData(from: changed)
        NotificationService.send(to: event.hostId, kind: .approval, title: approve ? "Event approved" : "Event rejected", message: event.title + (note.map { ": " + $0 } ?? ""))
        try log((approve ? "Approved event " : "Rejected event ") + event.title, admin: admin)
    }

    func review(application: RoleApplication, approve: Bool, note: String?, admin: AppUser) async throws {
        guard !isPreview else { return }
        var changed = application
        changed.status = approve ? .approved : .rejected
        changed.adminNote = note
        try db.collection("roleApplications").document(changed.id).setData(from: changed)
        if approve {
            try await db.collection("users").document(application.userId).updateData([
                "role": application.requestedRole.rawValue,
                "businessName": application.displayName
            ])
        }
        NotificationService.send(to: application.userId, kind: .approval, title: approve ? "You are now a " + application.requestedRole.rawValue : "Role request rejected", message: note ?? "")
        try log((approve ? "Approved role for " : "Rejected role for ") + application.userName, admin: admin)
    }

    func removeContent(of report: Report, admin: AppUser) async throws {
        guard !isPreview else { return }
        let target = db.collection(collectionName(for: report.targetType)).document(report.targetId)
        switch report.targetType {
        case .review:
            try await target.updateData(["isHidden": true])
            // The hidden review must not count in the activity's rating any more
            if let review = try? await target.getDocument(as: Review.self) {
                await ReviewsViewModel.updateRating(activityId: review.activityId)
            }
        case .post:
            try await target.delete()
        case .activity:
            // Rejected (not Paused), so the provider can't just press Resume.
            // They must fix it, and it goes back to the admin.
            try await target.updateData([
                "status": ApprovalStatus.rejected.rawValue,
                "adminNote": "Removed after a report: " + report.reason
            ])
            if let activity = try? await target.getDocument(as: Activity.self) {
                NotificationService.send(to: activity.providerId, kind: .approval, title: "Listing removed", message: activity.title + ": " + report.reason)
            }
        case .event:
            try await target.updateData(["status": ApprovalStatus.cancelled.rawValue])
            // Tell the host and everyone going
            if let event = try? await target.getDocument(as: CommunityEvent.self) {
                NotificationService.send(to: event.hostId, kind: .event, title: "Event removed", message: event.title + ": " + report.reason)
                for id in event.attendeeIds {
                    NotificationService.send(to: id, kind: .event, title: "Event cancelled", message: event.title)
                }
            }
        case .user:
            try await target.updateData(["isSuspended": true])
        }
        try close(report, as: .resolved, admin: admin)
    }

    func close(_ report: Report, as status: ReportStatus, admin: AppUser) throws {
        guard !isPreview else { return }
        var changed = report
        changed.status = status
        try db.collection("reports").document(changed.id).setData(from: changed)
        NotificationService.send(to: report.reporterId, kind: .report, title: "Report " + status.rawValue.lowercased(), message: report.targetTitle)
        try log(status.rawValue + " report: " + report.targetTitle, admin: admin)
    }

    func toggleSuspend(_ user: AppUser, admin: AppUser) throws {
        // Admins can suspend normal users. Only the super admin can suspend another admin.
        // Nobody can suspend the super admin or themselves.
        guard !isPreview, !user.isSuper, user.id != admin.id, user.role != .admin || admin.isSuper else { return }
        var changed = user
        changed.isSuspended.toggle()
        try db.collection("users").document(changed.id).setData(from: changed)
        try log((changed.isSuspended ? "Suspended " : "Unsuspended ") + user.email, admin: admin)
    }

    // Only the super admin can change roles (for example make someone an Admin).
    func setRole(_ user: AppUser, to role: UserRole, admin: AppUser) throws {
        guard !isPreview, admin.isSuper, !user.isSuper, user.id != admin.id, user.role != role else { return }
        var changed = user
        changed.role = role
        if (role == .host || role == .provider) && changed.businessName == nil {
            changed.businessName = user.firstName + " " + user.lastName
        }
        try db.collection("users").document(changed.id).setData(from: changed)
        try log("Changed role of " + user.email + " to " + role.rawValue, admin: admin)
        NotificationService.send(to: user.id, kind: .approval, title: "Your role changed", message: "You are now a " + role.rawValue)
    }

    private func collectionName(for target: ReportTarget) -> String {
        switch target {
        case .review: return "reviews"
        case .post: return "posts"
        case .activity: return "activities"
        case .event: return "events"
        case .user: return "users"
        }
    }

    static var preview: AdminViewModel {
        let viewModel = AdminViewModel()
        viewModel.isPreview = true
        viewModel.pendingActivities = SampleData.activities.filter { $0.status == .pending }
        viewModel.pendingEvents = SampleData.events.filter { $0.status == .pending }
        viewModel.pendingApplications = SampleData.roleApplications
        viewModel.openReports = SampleData.reports
        viewModel.users = SampleData.users
        viewModel.adminLog = SampleData.adminLog
        return viewModel
    }
}
