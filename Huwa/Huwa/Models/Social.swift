//
//  Social.swift
//

import Foundation

struct Post: Identifiable, Hashable, Codable {
    var id: String = UUID().uuidString
    var authorId: String
    var authorName: String
    var experienceId: String?
    var text: String
    var category: String?
    var imageURL: String?
    var likedBy: [String]
    var commentCount: Int
    var date: Date
}

struct AppNotification: Identifiable, Hashable, Codable {
    var id: String = UUID().uuidString
    var userId: String
    var kind: NotificationKind
    var title: String
    var message: String
    var isRead: Bool
    var date: Date
}

enum NotificationKind: String, CaseIterable, Codable {
    case booking = "Booking"
    case reminder = "Reminder"
    case badge = "Badge"
    case social = "Social"
    case review = "Review"
    case event = "Event"
    case approval = "Approval"
    case report = "Report"
}
