
import Foundation
import FirebaseFirestore

extension SampleData {
    static let abbasPottery = Booking(id: "sample-abbasPottery", activityId: pottery.id, activityTitle: pottery.title, sessionId: potterySoon.id, providerId: abdulaziz.id, userId: abbas.id, userName: "Abbas Alasfoor", date: potterySoon.date, participants: 1, totalPrice: 15, paymentMethod: .benefitPay, status: .confirmed, reference: "HUW-1042")
    static let abbasKayak = Booking(id: "sample-abbasKayak", activityId: kayak.id, activityTitle: kayak.title, sessionId: kayakPast.id, providerId: abdulaziz.id, userId: abbas.id, userName: "Abbas Alasfoor", date: kayakPast.date, participants: 1, totalPrice: 20, paymentMethod: .card, status: .completed, reference: "HUW-0987")
    static let jamalPottery = Booking(id: "sample-jamalPottery", activityId: pottery.id, activityTitle: pottery.title, sessionId: potteryPast.id, providerId: abdulaziz.id, userId: jamal.id, userName: "Jamal Almahhari", date: potteryPast.date, participants: 2, totalPrice: 30, paymentMethod: .applePay, status: .completed, reference: "HUW-0950")
    static let bookings = [abbasPottery, abbasKayak, jamalPottery]

    /// Writes these samples to Firestore (called from the upload button on my main screen).
    static func uploadBookings() throws {
        let db = Firestore.firestore()
        for item in bookings { try db.collection("bookings").document(item.id).setData(from: item) }
    }
}
