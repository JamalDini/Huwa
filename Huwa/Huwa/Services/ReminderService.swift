//
//  ReminderService.swift
//

import Foundation
import UserNotifications

final class ReminderService: NSObject, UNUserNotificationCenterDelegate {
    static let shared = ReminderService()

    static var isPreview: Bool {
        ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1"
    }


    static func schedule(id: String, title: String, body: String, at date: Date) {
        guard !isPreview else { return }
        let dayBefore = date.addingTimeInterval(-86_400)
        let hourBefore = date.addingTimeInterval(-3_600)
        let fireDate = dayBefore > Date() ? dayBefore : hourBefore
        guard fireDate > Date() else { return }        // too late for a reminder

        let center = UNUserNotificationCenter.current()
        center.delegate = shared                       // so it also shows while the app is open
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            guard granted else { return }
            let content = UNMutableNotificationContent()
            content.title = title
            content.body = body
            content.sound = .default
            let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
            let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
            center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
        }
    }

    static func cancel(id: String) {
        guard !isPreview else { return }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}

