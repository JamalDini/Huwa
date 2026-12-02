//
//  Review.swift
//

import Foundation

struct Review: Identifiable, Hashable, Codable {
    var id: String = UUID().uuidString
    var activityId: String
    var userId: String
    var userName: String
    // 1 to 5 stars
    var rating: Int
    var comment: String
    var photoURLs: [String]
    var providerReply: String?
    var helpfulCount: Int
    var isHidden: Bool
    var date: Date
}

