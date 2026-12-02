//
//  SampleData+Booking.swift
//

import Foundation
import FirebaseFirestore

extension SampleData {
    static let saraPottery = Booking(id: "sample-saraPottery", activityId: pottery.id, activityTitle: pottery.title, sessionId: potterySoon.id, providerId: khalid.id, userId: sara.id, userName: "Sara Ali", date: potterySoon.date, participants: 1, totalPrice: 15, paymentMethod: .benefitPay, status: .confirmed, reference: "HUW-1042")
    static let saraKayak = Booking(id: "sample-saraKayak", activityId: kayak.id, activityTitle: kayak.title, sessionId: kayakPast.id, providerId: khalid.id, userId: sara.id, userName: "Sara Ali", date: kayakPast.date, participants: 1, totalPrice: 20, paymentMethod: .card, status: .completed, reference: "HUW-0987")
    static let aliPottery = Booking(id: "sample-aliPottery", activityId: pottery.id, activityTitle: pottery.title, sessionId: potteryPast.id, providerId: khalid.id, userId: ali.id, userName: "Ali Mansoor", date: potteryPast.date, participants: 2, totalPrice: 30, paymentMethod: .applePay, status: .completed, reference: "HUW-0950")
    static let bookings = [saraPottery, saraKayak, aliPottery]

    /// Writes these samples to Firestore (called from the upload button on my main screen).
    static func uploadBookings() throws {
        let db = Firestore.firestore()
        for item in bookings { try db.collection("bookings").document(item.id).setData(from: item) }
    }
}
