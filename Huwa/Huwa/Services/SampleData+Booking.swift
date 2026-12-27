
import Foundation
import FirebaseFirestore

extension SampleData {
    static let abbasPottery = Booking(id: "sample-abbasPottery", activityId: pottery.id, activityTitle: pottery.title, sessionId: potterySoon.id, providerId: abdulaziz.id, userId: abbas.id, userName: "Abbas Alasfoor", date: potterySoon.date, participants: 1, totalPrice: 15.5, paymentMethod: .card, status: .confirmed, reference: "HUWA-7K2Q9")
    static let abbasKayak = Booking(id: "sample-abbasKayak", activityId: kayak.id, activityTitle: kayak.title, sessionId: kayakPast.id, providerId: abdulaziz.id, userId: abbas.id, userName: "Abbas Alasfoor", date: kayakPast.date, participants: 1, totalPrice: 20.5, paymentMethod: .card, status: .completed, reference: "HUWA-M4P8X")
    static let jamalPottery = Booking(id: "sample-jamalPottery", activityId: pottery.id, activityTitle: pottery.title, sessionId: potteryPast.id, providerId: abdulaziz.id, userId: jamal.id, userName: "Jamal Almahhari", date: potteryPast.date, participants: 2, totalPrice: 30.5, paymentMethod: .card, status: .completed, reference: "HUWA-R3T6W")
    static let bookings = [abbasPottery, abbasKayak, jamalPottery]


    /// Writes these samples to Firestore (called from the upload button on my main screen).
    static func uploadBookings() throws {
        let db = Firestore.firestore()
        for item in bookings { try db.collection("bookings").document(item.id).setData(from: item) }
    }


    static func fixOldPayments() async {
        let db = Firestore.firestore()
        let removed = ["BenefitPay", "Apple Pay", "Pay at venue"]
        guard let snapshot = try? await db.collection("bookings").whereField("paymentMethod", in: removed).getDocuments() else { return }
        for document in snapshot.documents {
            try? await document.reference.updateData(["paymentMethod": "Card"])
        }
    }
}
