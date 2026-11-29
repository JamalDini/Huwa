//
//  Social.swift
//

import Foundation

struct Post: Identifiable, Hashable {
    let id = UUID()
    var authorId: UUID
    var authorName: String
    var experienceId: UUID?
    var text: String
    var category: String?
    var imageURL: String?
    var likedBy: [UUID]
    var commentCount: Int
    var date: Date
}

struct AppNotification: Identifiable, Hashable {
    let id = UUID()
    var userId: UUID
    var kind: NotificationKind
    var title: String
    var message: String
    var isRead: Bool
    var date: Date
}

enum NotificationKind: String, CaseIterable {
    case booking = "Booking"
    case reminder = "Reminder"
    case badge = "Badge"
    case social = "Social"
    case review = "Review"
    case event = "Event"
    case approval = "Approval"
    case report = "Report"
}
