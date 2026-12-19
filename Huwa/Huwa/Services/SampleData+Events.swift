//
//  SampleData+Events.swift

//

import Foundation
import FirebaseFirestore

extension SampleData {
    static let cleanUp = CommunityEvent(id: "sample-cleanUp", title: "Beach Clean-up", details: "Help us clean Karbabad beach.", category: "Outdoors", symbol: "mountain.2", hostId: ahmed.id, hostName: "Green Beaches Bahrain", date: Date().addingTimeInterval(3 * day), locationName: "Karbabad Beach", latitude: 26.2310, longitude: 50.5330, capacity: 40, ticketPrice: 0, attendeeIds: [abbas.id], whatToBring: ["Water", "Hat"], imageURL: nil, hostUpdate: "Gloves and bags are provided.", status: .approved)
    static let nightPhoto = CommunityEvent(id: "sample-nightPhoto", title: "Night Photo Meetup", details: "Shoot the Manama skyline together.", category: "Photography", symbol: "camera", hostId: ahmed.id, hostName: "Green Beaches Bahrain", date: Date().addingTimeInterval(5 * day), locationName: "Bahrain Bay", latitude: 26.2440, longitude: 50.5800, capacity: 20, ticketPrice: 3, attendeeIds: [], whatToBring: ["Camera", "Tripod"], imageURL: nil, hostUpdate: nil, status: .pending)
    static let events = [cleanUp, nightPhoto]

    static func uploadEvents() throws {
        let db = Firestore.firestore()
        for item in events { try db.collection("events").document(item.id).setData(from: item) }
    }
}
