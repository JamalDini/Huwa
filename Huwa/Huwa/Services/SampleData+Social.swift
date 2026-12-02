//
//  SampleData+Social.swift
//  Huwa
//
//  Mohammed: sample posts, notifications, reports, role requests and admin log (F07, F10).
//

import Foundation
import FirebaseFirestore

extension SampleData {
    static let aliPost = Post(id: "sample-aliPost", authorId: ali.id, authorName: "Ali Mansoor", experienceId: nil, text: "Best sunset paddle so far!", category: "Water Sports", imageURL: nil, likedBy: [sara.id], commentCount: 0, date: Date().addingTimeInterval(-7_200))
    static let posts = [
        aliPost,
        Post(authorId: sara.id, authorName: "Sara Ali", experienceId: nil, text: "First time kayaking!", category: "Water Sports", imageURL: nil, likedBy: [], commentCount: 0, date: Date().addingTimeInterval(-day))
    ]
    static let notifications = [
        AppNotification(userId: sara.id, kind: .booking, title: "Booking confirmed", message: "Beginner Pottery Workshop", isRead: false, date: Date().addingTimeInterval(-3_600))
    ]
    static let reports = [
        Report(targetType: .post, targetId: aliPost.id, targetTitle: "Post by Ali Mansoor", reason: "Spam", details: "Same text posted many times.", reporterId: ali.id, status: .open)
    ]
    static let roleApplications = [
        RoleApplication(userId: ali.id, userName: "Ali Mansoor", requestedRole: .host, displayName: "Muharraq Paddlers", details: "I want to organise monthly kayak meetups.", status: .pending, adminNote: nil)
    ]

    static let adminLog = [AdminAction(adminName: "Noor", text: "Approved Beginner Pottery Workshop", date: Date().addingTimeInterval(-20 * day))]

    
    static func uploadSocial() throws {
        let db = Firestore.firestore()
        for item in posts { try db.collection("posts").document(item.id).setData(from: item) }
        for item in notifications { try db.collection("notifications").document(item.id).setData(from: item) }
        for item in reports { try db.collection("reports").document(item.id).setData(from: item) }
        for item in roleApplications { try db.collection("roleApplications").document(item.id).setData(from: item) }
        for item in adminLog { try db.collection("adminLog").document(item.id).setData(from: item) }
    }
}
