//
//  Moderation.swift
//  Huwa
//

import Foundation

struct Report: Identifiable, Hashable, Codable {
    var id: String = UUID().uuidString
    var targetType: ReportTarget
    var targetId: String
    var targetTitle: String
    var reason: String
    var details: String
    var reporterId: String
    var status: ReportStatus
}

// An Explorer asking to become a host or provider.
struct RoleApplication: Identifiable, Hashable, Codable {
    var id: String = UUID().uuidString
    var userId: String
    var userName: String
    var requestedRole: UserRole
    var displayName: String
    var details: String
    var status: ApprovalStatus
    var adminNote: String?
}

enum ReportTarget: String, CaseIterable, Codable {
    case review = "Review"
    case activity = "Activity"
    case event = "Event"
    case user = "User"
    case post = "Post"
}

enum ReportStatus: String, CaseIterable, Codable {
    case open = "Open"
    case resolved = "Resolved"
    case dismissed = "Dismissed"
}

// One admin decision, kept for accountability.
struct AdminAction: Identifiable, Hashable, Codable {
    var id: String = UUID().uuidString
    var adminName: String
    var text: String
    var date: Date
}
