//
//  SampleData+Reviews.swift
//  Huwa
//
//  Ahmed: sample reviews (F05).
//


import Foundation
import FirebaseFirestore

extension SampleData {
    static let kayakReview = Review(id: "sample-kayakReview", activityId: kayak.id, userId: abbas.id, userName: "Abbas Alasfoor", rating: 4, comment: "Great sunset, a bit windy.", photoURLs: [], providerReply: nil, helpfulCount: 3, isHidden: false, date: Date().addingTimeInterval(-6 * day))
    static let potteryReview = Review(id: "sample-potteryReview", activityId: pottery.id, userId: jamal.id, userName: "Jamal Almahhari", rating: 5, comment: "Loved it! The teacher was very patient.", photoURLs: [], providerReply: "Thank you Jamal!", helpfulCount: 12, isHidden: false, date: Date().addingTimeInterval(-5 * day))
    static let reviews = [kayakReview, potteryReview]


    // Writes these samples to Firestore (called from the upload button on my main screen).

    /// Writes these samples to Firestore (called from the upload button on my main screen).
    static func uploadReviews() throws {
        let db = Firestore.firestore()
        for item in reviews { try db.collection("reviews").document(item.id).setData(from: item) }
    }
}
