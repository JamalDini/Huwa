//
//  EventsViewModel.swift
//

import Foundation
import Observation
import FirebaseFirestore
import FirebaseAnalytics

enum EventError: LocalizedError {
    case full, notOpen
    var errorDescription: String? {
        switch self {
        case .full: return "This event is full."
        case .notOpen: return "This event is not open."
        }
    }
}

@Observable
class EventsViewModel {
    var events: [CommunityEvent] = []
    var attendees: [AppUser] = []
    var errorMessage: String?

    @ObservationIgnored var isPreview = false
    @ObservationIgnored private var listener: ListenerRegistration?
    private var db: Firestore { Firestore.firestore() }

    func startListening() {
        guard !isPreview, listener == nil else { return }
        listener = db.collection("events").addSnapshotListener { [weak self] snapshot, error in
            if let error {
                self?.errorMessage = error.localizedDescription
                return
            }
            let events = (snapshot?.documents ?? []).compactMap { try? $0.data(as: CommunityEvent.self) }
            self?.events = events
            // If the host cancelled an event, remove its reminder on this phone
            for event in events where event.status == .cancelled {
                ReminderService.cancel(id: "event-" + event.id)
            }
        }
    }

    var upcoming: [CommunityEvent] {
        events.filter { $0.status == .approved && $0.date > Date() }.sorted { $0.date < $1.date }
    }

    func events(hostedBy hostId: String) -> [CommunityEvent] {
        events.filter { $0.hostId == hostId }.sorted { $0.date < $1.date }
    }


    func save(_ event: CommunityEvent, isNew: Bool) async throws {
        guard !isPreview else { return }
        try db.collection("events").document(event.id).setData(from: event)
        if isNew {
            Analytics.logEvent("create_event", parameters: ["category": event.category])
        }
        await NotificationService.notifyAdmins(title: "Event to review", message: event.title)
    }


    func toggleJoin(_ event: CommunityEvent, userId: String) throws {
        var changed = event
        if changed.attendeeIds.contains(userId) {
            changed.attendeeIds.removeAll { $0 == userId }
            ReminderService.cancel(id: "event-" + changed.id)
        } else if changed.attendeeIds.count >= changed.capacity {
            throw EventError.full
        } else if changed.status != .approved {
            throw EventError.notOpen
        } else {
            changed.attendeeIds.append(userId)
            if !isPreview {
                Analytics.logEvent(AnalyticsEventJoinGroup, parameters: [AnalyticsParameterGroupID: changed.id])
                NotificationService.send(to: userId, kind: .event, title: "You're going!", message: changed.title)
                // Reminder on the phone the day before
                ReminderService.schedule(id: "event-" + changed.id, title: "Tomorrow: " + changed.title, body: changed.date.formatted(date: .omitted, time: .shortened) + " · " + changed.locationName, at: changed.date)
            }
        }
        guard !isPreview else { return }
        try db.collection("events").document(changed.id).setData(from: changed)
    }

    func loadAttendees(of event: CommunityEvent) async {
        guard !isPreview else { return }
        guard !event.attendeeIds.isEmpty else {
            attendees = []
            return
        }
        let snapshot = try? await db.collection("users")
            .whereField(FieldPath.documentID(), in: Array(event.attendeeIds.prefix(30)))
            .getDocuments()
        attendees = (snapshot?.documents ?? []).compactMap { try? $0.data(as: AppUser.self) }
    }

    func sendUpdate(_ text: String, to event: CommunityEvent) throws {
        guard !isPreview else { return }
        var changed = event
        changed.hostUpdate = text
        try db.collection("events").document(changed.id).setData(from: changed)
        for id in event.attendeeIds {
            NotificationService.send(to: id, kind: .event, title: event.title, message: text)
        }
    }

    func cancel(_ event: CommunityEvent) throws {
        guard !isPreview else { return }
        var changed = event
        changed.status = .cancelled
        try db.collection("events").document(changed.id).setData(from: changed)
        for id in event.attendeeIds {
            NotificationService.send(to: id, kind: .event, title: "Event cancelled", message: event.title)
        }
    }

    static var preview: EventsViewModel {
        let viewModel = EventsViewModel()
        viewModel.isPreview = true
        viewModel.events = SampleData.events
        viewModel.attendees = [SampleData.abbas]
        return viewModel
    }
}
