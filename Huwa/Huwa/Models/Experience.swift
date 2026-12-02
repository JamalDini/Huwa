//
//  Experience.swift
//

import Foundation

// item in the user's Hobby Log.
struct ExperienceEntry: Identifiable, Hashable, Codable {
    var id: String = UUID().uuidString
    var userId: String
    var title: String
    var category: String
    var date: Date
    var durationMinutes: Int
    var locationName: String
    var notes: String
    /// 0 = not rated, 1 to 5 stars
    var rating: Int
    /// true = from a booking (full points), false = added by the user (half points)
    var isVerified: Bool
    var activityId: String?
    var isPublic: Bool
    var photoURLs: [String]
    var points: Int
}

struct Badge: Identifiable, Hashable, Codable {
    var id: String
    var title: String
    var symbol: String
    var requirement: String
    var category: String?
    var target: Int
    var rewardPoints: Int
    var reward: String?

    static let allBadges = [
        Badge(id: "first-step", title: "First Step", symbol: "figure.walk", requirement: "Log your first experience", category: nil, target: 1, rewardPoints: 50, reward: nil),
        Badge(id: "clay-hands", title: "Clay Hands", symbol: "paintpalette", requirement: "Try 3 arts activities", category: "Arts & Crafts", target: 3, rewardPoints: 150, reward: "10% off at Clay Studio Bahrain"),
        Badge(id: "sea-explorer", title: "Sea Explorer", symbol: "water.waves", requirement: "Try 3 water activities", category: "Water Sports", target: 3, rewardPoints: 150, reward: "Free kayak rental"),
        Badge(id: "explorer-10", title: "Explorer 10", symbol: "map", requirement: "Log 10 experiences", category: nil, target: 10, rewardPoints: 300, reward: "BHD 5 voucher")
    ]
}

struct EarnedBadge: Identifiable, Hashable, Codable {
    var id: String = UUID().uuidString
    var userId: String
    var badgeId: String
    var date: Date
    var rewardCode: String?
}

// Ranks from points.
struct Rank: Identifiable, Hashable, Codable {
    var id: String = UUID().uuidString
    var title: String
    var minimumPoints: Int
    var perk: String

    static let allRanks = [
        Rank(title: "Local Visitor", minimumPoints: 0, perk: "Welcome badge"),
        Rank(title: "Curious Resident", minimumPoints: 1_000, perk: "5% partner discounts"),
        Rank(title: "Active Pathfinder", minimumPoints: 2_000, perk: "Early access to new workshops"),
        Rank(title: "Culture Ambassador", minimumPoints: 4_000, perk: "15% partner discounts"),
        Rank(title: "Island Legend", minimumPoints: 7_500, perk: "Invite to the yearly Huwa meetup")
    ]
}
