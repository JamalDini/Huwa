//
//  DiscoverViewModel.swift
//  Huwa
//
//

import Foundation
import Observation
import FirebaseFirestore
import FirebaseAnalytics

@Observable
class DiscoverViewModel {
    var activities: [Activity] = []      // approved activities only
    var errorMessage: String?

    @ObservationIgnored var isPreview = false
    @ObservationIgnored private var listener: ListenerRegistration?

    // Live updates: a new or changed activity shows up without refreshing
    func startListening() {
        guard !isPreview, listener == nil else { return }
        listener = Firestore.firestore().collection("activities")
            .whereField("status", isEqualTo: ApprovalStatus.approved.rawValue)
            .addSnapshotListener { [weak self] snapshot, error in
                if let error {
                    self?.errorMessage = error.localizedDescription
                    return
                }
                self?.activities = (snapshot?.documents ?? []).compactMap { try? $0.data(as: Activity.self) }
            }
    }

    // Search text, category, then the filters. With no search or category,
    // activities that match the user's interests come first ("For you").
    func results(searchText: String, category: String?, interests: [String], filters: ActivityFilters) -> [Activity] {
        var list = activities
        if !searchText.isEmpty {
            list = list.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.category.localizedCaseInsensitiveContains(searchText) ||
                $0.area.localizedCaseInsensitiveContains(searchText)
            }
        }
        if let category {
            list = list.filter { $0.category == category }
        } else if searchText.isEmpty && !interests.isEmpty {
            list.sort { interests.contains($0.category) && !interests.contains($1.category) }
        }
        return filters.apply(to: list)
    }

    func logSearch(_ text: String) {
        guard !text.isEmpty else { return }
        Analytics.logEvent(AnalyticsEventSearch, parameters: [AnalyticsParameterSearchTerm: text])
    }

    /// Adds or removes the activity from the user's saved list.
    func toggleSave(_ activity: Activity, auth: AuthViewModel) throws {
        guard var user = auth.profile else { return }
        if let index = user.savedActivityIds.firstIndex(of: activity.id) {
            user.savedActivityIds.remove(at: index)
        } else {
            user.savedActivityIds.append(activity.id)
            if !isPreview {
                Analytics.logEvent("save_activity", parameters: ["title": activity.title])
            }
        }
        try auth.saveProfile(user)
    }

    static var preview: DiscoverViewModel {
        let viewModel = DiscoverViewModel()
        viewModel.isPreview = true
        viewModel.activities = SampleData.activities.filter { $0.status == .approved }
        return viewModel
    }
}

