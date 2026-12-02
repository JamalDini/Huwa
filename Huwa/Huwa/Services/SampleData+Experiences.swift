//
//  SampleData+Experiences.swift
//  Huwa
//
//  Abbas: sample experiences and badges (F03).
//

import Foundation
import FirebaseFirestore

extension SampleData {
    static let kayakLog = ExperienceEntry(id: "sample-kayakLog", userId: abbas.id, title: "Sunset Kayaking", category: "Water Sports", date: kayakPast.date, durationMinutes: 90, locationName: "Amwaj", notes: "First time kayaking!", rating: 5, isVerified: true, activityId: kayak.id, isPublic: true, photoURLs: [], points: 100)
    static let run = ExperienceEntry(id: "sample-run", userId: abbas.id, title: "Morning run", category: "Sports", date: Date().addingTimeInterval(-2 * day), durationMinutes: 40, locationName: "Prince Khalifa Park", notes: "", rating: 0, isVerified: false, activityId: nil, isPublic: false, photoURLs: [], points: 50)
    static let experiences = [kayakLog, run]
    static let earnedBadges = [EarnedBadge(userId: abbas.id, badgeId: "first-step", date: kayakPast.date, rewardCode: nil)]

    /// Writes these samples to Firestore (called from the upload button on my main screen).
    static func uploadExperiences() throws {
        let db = Firestore.firestore()
        for item in experiences { try db.collection("experiences").document(item.id).setData(from: item) }
        for item in earnedBadges { try db.collection("earnedBadges").document(item.id).setData(from: item) }
    }
}
