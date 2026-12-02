//
//  NotificationService.swift
//  Huwa
//
//  Saves in-app notifications to the "notifications" collection. Everyone can use it.
//

import Foundation
import FirebaseFirestore

enum NotificationService {
    static func send(to userId: String, kind: NotificationKind, title: String, message: String) {
        let item = AppNotification(userId: userId, kind: kind, title: title, message: message, isRead: false, date: Date())
        try? Firestore.firestore().collection("notifications").document(item.id).setData(from: item)
    }

    // Used when something needs the admin's approval.
    static func notifyAdmins(title: String, message: String) async {
        let snapshot = try? await Firestore.firestore().collection("users")
            .whereField("role", isEqualTo: UserRole.admin.rawValue)
            .getDocuments()
        for document in snapshot?.documents ?? [] {
            send(to: document.documentID, kind: .approval, title: title, message: message)
        }
    }
}
