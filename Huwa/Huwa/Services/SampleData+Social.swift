//
//  SampleData+Social.swift
//  Huwa
//
//  Mohammed: sample posts, notifications, reports, role requests and admin log (F07, F10).
//

import Foundation
import FirebaseFirestore

extension SampleData {
    static let jamalPost = Post(id: "sample-jamalPost", authorId: jamal.id, authorName: "Jamal Almahhari", experienceId: nil, text: "Best sunset paddle so far!", category: "Water Sports", imageURL: nil, likedBy: [abbas.id], commentCount: 0, date: Date().addingTimeInterval(-7_200))
    static let posts = [
        jamalPost,
        Post(authorId: abbas.id, authorName: "Abbas Alasfoor", experienceId: nil, text: "First time kayaking!", category: "Water Sports", imageURL: nil, likedBy: [], commentCount: 0, date: Date().addingTimeInterval(-day))
    ]
    static let notifications = [
        AppNotification(userId: abbas.id, kind: .booking, title: "Booking confirmed", message: "Beginner Pottery Workshop", isRead: false, date: Date().addingTimeInterval(-3_600))
    ]
    static let reports = [
        Report(targetType: .post, targetId: jamalPost.id, targetTitle: "Post by Jamal Almahhari", reason: "Spam", details: "Same text posted many times.", reporterId: jamal.id, status: .open)
    ]
    static let roleApplications = [
        RoleApplication(userId: jamal.id, userName: "Jamal Almahhari", requestedRole: .host, displayName: "Muharraq Paddlers", details: "I want to organise monthly kayak meetups.", status: .pending, adminNote: nil)
    ]

    static let adminLog = [AdminAction(adminName: "Mohammed", text: "Approved Beginner Pottery Workshop", date: Date().addingTimeInterval(-20 * day))]

    /// Writes these samples to Firestore (called from the upload button on my main screen).
    static func uploadSocial() throws {
        let db = Firestore.firestore()
        for item in posts { try db.collection("posts").document(item.id).setData(from: item) }
        for item in notifications { try db.collection("notifications").document(item.id).setData(from: item) }
        for item in reports { try db.collection("reports").document(item.id).setData(from: item) }
        for item in roleApplications { try db.collection("roleApplications").document(item.id).setData(from: item) }
        for item in adminLog { try db.collection("adminLog").document(item.id).setData(from: item) }
    }
}
