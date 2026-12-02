//
//  AppUser.swift
//

import Foundation

struct AppUser: Identifiable, Hashable, Codable {
    var id: String = UUID().uuidString
    var firstName: String
    var lastName: String
    var email: String
    var role: UserRole
    var interests: [String]
    var homeArea: String
    var bio: String
    var photoURL: String?
    var points: Int
    var isProfilePublic: Bool
    var isSuspended: Bool
    var followingIds: [String]
    var savedActivityIds: [String]
    var searchRadiusKm: Double
    /// Shown instead of the name for providers and hosts, e.g. "Sand Studio Bahrain"
    var businessName: String?
}

enum UserRole: String, CaseIterable, Codable {
    case explorer = "Explorer"
    case host = "Community Host"
    case provider = "Activity Provider"
    case admin = "Admin"
}
