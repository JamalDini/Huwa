//
//  HobbyLogViewModel.swift
//

import Foundation
import Observation
import FirebaseFirestore
import FirebaseAnalytics

@Observable
class HobbyLogViewModel {
    var experiences: [ExperienceEntry] = []
    var completedBookings: [Booking] = []
    var earnedBadges: [EarnedBadge] = []
    var errorMessage: String?

    @ObservationIgnored var isPreview = false
    @ObservationIgnored private var listeners: [ListenerRegistration] = []
    private var db: Firestore { Firestore.firestore() }


    func startListening(userId: String) {
        guard !isPreview, listeners.isEmpty else { return }
        listeners.append(db.collection("experiences").whereField("userId", isEqualTo: userId)
            .addSnapshotListener { [weak self] snapshot, _ in
                self?.experiences = (snapshot?.documents ?? [])
                    .compactMap { try? $0.data(as: ExperienceEntry.self) }
                    .sorted { $0.date > $1.date }
            })
        listeners.append(db.collection("bookings").whereField("userId", isEqualTo: userId)
            .addSnapshotListener { [weak self] snapshot, _ in
                self?.completedBookings = (snapshot?.documents ?? [])
                    .compactMap { try? $0.data(as: Booking.self) }
                    .filter { $0.status == .completed }
            })
        listeners.append(db.collection("earnedBadges").whereField("userId", isEqualTo: userId)
            .addSnapshotListener { [weak self] snapshot, _ in
                self?.earnedBadges = (snapshot?.documents ?? []).compactMap { try? $0.data(as: EarnedBadge.self) }
            })
    }

    var totalHours: Int {
        experiences.map { $0.durationMinutes }.reduce(0, +) / 60
    }

    var bookingsToLog: [Booking] {
        completedBookings.filter { booking in
            !experiences.contains { $0.activityId == booking.activityId }
        }
    }


    func add(_ entry: ExperienceEntry, auth: AuthViewModel) throws {
        guard !isPreview else { return }
        try db.collection("experiences").document(entry.id).setData(from: entry)
        experiences.append(entry)
        try changePoints(by: entry.points, auth: auth)
        Analytics.logEvent("add_experience", parameters: ["category": entry.category, "verified": entry.isVerified ? "yes" : "no"])
        try checkBadges(auth: auth)                 // Task 4
    }

    func update(_ entry: ExperienceEntry) throws {
        guard !isPreview else { return }
        try db.collection("experiences").document(entry.id).setData(from: entry)
    }

    func delete(_ entry: ExperienceEntry, auth: AuthViewModel) async throws {
        guard !isPreview else { return }
        try await db.collection("experiences").document(entry.id).delete()
        try changePoints(by: -entry.points, auth: auth)
    }

    func changePoints(by amount: Int, auth: AuthViewModel) throws {
        guard var user = auth.profile else { return }
        let oldRank = rank(for: user.points)
        user.points = max(0, user.points + amount)
        try auth.saveProfile(user)

        let newRank = rank(for: user.points)
        if newRank.minimumPoints > oldRank.minimumPoints {
            NotificationService.send(to: user.id, kind: .badge, title: "New rank!", message: "You are now a " + newRank.title + ". " + newRank.perk)
            Analytics.logEvent(AnalyticsEventLevelUp, parameters: [AnalyticsParameterLevel: newRank.minimumPoints])
        }
    }


    func progress(for badge: Badge) -> Int {
        let list = experiences.filter { $0.isVerified && (badge.category == nil || $0.category == badge.category) }
        return Set(list.map { $0.title }).count
    }

    func hasEarned(_ badge: Badge) -> Bool {
        earnedBadges.contains { $0.badgeId == badge.id }
    }

    func checkBadges(auth: AuthViewModel) throws {
        guard let user = auth.profile else { return }
        for badge in Badge.allBadges where !hasEarned(badge) && progress(for: badge) >= badge.target {
            let code = badge.reward == nil ? nil : "HUWA-" + String(Int.random(in: 1000...9999))
            let earned = EarnedBadge(userId: user.id, badgeId: badge.id, date: Date(), rewardCode: code)
            try db.collection("earnedBadges").document(earned.id).setData(from: earned)
            earnedBadges.append(earned)
            try changePoints(by: badge.rewardPoints, auth: auth)
            Analytics.logEvent(AnalyticsEventUnlockAchievement, parameters: [AnalyticsParameterAchievementID: badge.id])
            NotificationService.send(to: user.id, kind: .badge, title: "New badge!", message: "You earned " + badge.title)
        }
    }

    func rank(for points: Int) -> Rank {
        Rank.allRanks.last { points >= $0.minimumPoints } ?? Rank.allRanks[0]
    }

    func nextRank(after rank: Rank) -> Rank? {
        Rank.allRanks.first { $0.minimumPoints > rank.minimumPoints }
    }

    static var preview: HobbyLogViewModel {
        let viewModel = HobbyLogViewModel()
        viewModel.isPreview = true
        viewModel.experiences = SampleData.experiences
        viewModel.completedBookings = SampleData.bookings.filter { $0.userId == SampleData.abbas.id && $0.status == .completed }
        viewModel.earnedBadges = SampleData.earnedBadges
        return viewModel
    }
}
