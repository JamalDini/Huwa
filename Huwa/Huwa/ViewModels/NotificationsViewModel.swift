//
//  NotificationsViewModel.swift
//  Huwa
//

import Foundation
import Observation
import FirebaseFirestore

@Observable
class NotificationsViewModel {
    var notifications: [AppNotification] = []
    var errorMessage: String?

    @ObservationIgnored var isPreview = false
    @ObservationIgnored private var listener: ListenerRegistration?

    // Live updates: Firestore sends the latest notifications every time they change
    func startListening(userId: String) {
        guard !isPreview, listener == nil else { return }
        listener = Firestore.firestore().collection("notifications")
            .whereField("userId", isEqualTo: userId)
            .addSnapshotListener { [weak self] snapshot, error in
                if let error {
                    self?.errorMessage = error.localizedDescription
                    return
                }
                self?.notifications = (snapshot?.documents ?? [])
                    .compactMap { try? $0.data(as: AppNotification.self) }
                    .sorted { $0.date > $1.date }
            }
    }

    func markAllRead() {
        for item in notifications where !item.isRead {
            var read = item
            read.isRead = true
            try? Firestore.firestore().collection("notifications").document(read.id).setData(from: read)
        }
    }

    static var preview: NotificationsViewModel {
        let viewModel = NotificationsViewModel()
        viewModel.isPreview = true
        viewModel.notifications = SampleData.notifications
        return viewModel
    }
}
