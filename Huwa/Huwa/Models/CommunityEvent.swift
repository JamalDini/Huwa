//
//  CommunityEvent.swift
//

import Foundation

struct CommunityEvent: Identifiable, Hashable, Codable {
    var id = UUID().uuidString
    var title: String
    var details: String
    var category: String
    var symbol: String
    var hostId: String
    var hostName: String
    var date: Date
    var locationName: String
    var latitude: Double
    var longitude: Double
    var capacity: Int
    // 0 means free RSVP
    var ticketPrice: Double
    var attendeeIds: [String]
    var whatToBring: [String]
    var imageURL: String?
    var hostUpdate: String?
    var status: ApprovalStatus
}
