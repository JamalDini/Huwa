//
//  Review.swift
//

import Foundation

struct Review: Identifiable, Hashable {
    let id = UUID()
    var activityId: UUID
    var userId: UUID
    var userName: String
    /// 1 to 5 stars
    var rating: Int
    var comment: String
    var photoURLs: [String]
    var providerReply: String?
    var helpfulCount: Int
    var isHidden: Bool
    var date: Date
}
