//
//  Activity.swift
//

import Foundation

struct Activity: Identifiable, Hashable {
    let id = UUID()
    var title: String
    var summary: String
    var category: String
    var symbol: String
    var difficulty: Difficulty
    var providerId: UUID
    var providerName: String
    /// Price per person in BHD. 0 means free.
    var price: Double
    var durationMinutes: Int
    var capacity: Int
    var minimumAge: Int
    var area: String
    var address: String
    var latitude: Double
    var longitude: Double
    var imageURL: String?
    var included: [String]
    var rating: Double
    var reviewCount: Int
    var status: ApprovalStatus
    var adminNote: String?
}

/// One time slot for an activity.
struct ActivitySession: Identifiable, Hashable {
    let id = UUID()
    var activityId: UUID
    var date: Date
    var capacity: Int
    var bookedCount: Int
}

enum Difficulty: String, CaseIterable {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case advanced = "Advanced"
}

/// Used by activities, events and role applications.
enum ApprovalStatus: String, CaseIterable {
    case pending = "Pending"
    case approved = "Approved"
    case rejected = "Rejected"
    case paused = "Paused"
    case cancelled = "Cancelled"
}
