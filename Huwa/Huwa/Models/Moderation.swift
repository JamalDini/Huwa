//
//  Moderation.swift
//  Huwa
//

import Foundation

struct Report: Identifiable, Hashable {
    let id = UUID()
    var targetType: ReportTarget
    var targetId: UUID
    var targetTitle: String
    var reason: String
    var details: String
    var reporterId: UUID
    var status: ReportStatus
}

/// An Explorer asking to become a host or provider.
struct RoleApplication: Identifiable, Hashable {
    let id = UUID()
    var userId: UUID
    var userName: String
    var requestedRole: UserRole
    var displayName: String
    var details: String
    var status: ApprovalStatus
    var adminNote: String?
}

enum ReportTarget: String, CaseIterable {
    case review = "Review"
    case activity = "Activity"
    case event = "Event"
    case user = "User"
    case post = "Post"
}

enum ReportStatus: String, CaseIterable {
    case open = "Open"
    case resolved = "Resolved"
    case dismissed = "Dismissed"
}
