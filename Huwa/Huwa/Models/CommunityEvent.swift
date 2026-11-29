//
//  CommunityEvent.swift
//

import Foundation

struct CommunityEvent: Identifiable, Hashable {
    let id = UUID()
    var title: String
    var details: String
    var category: String
    var symbol: String
    var hostId: UUID
    var hostName: String
    var date: Date
    var locationName: String
    var latitude: Double
    var longitude: Double
    var capacity: Int
    /// 0 means free RSVP
    var ticketPrice: Double
    var attendeeIds: [UUID]
    var whatToBring: [String]
    var imageURL: String?
    var hostUpdate: String?
    var status: ApprovalStatus
}
