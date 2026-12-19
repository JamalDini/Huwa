//
//  ApprovalsView.swift
//

import SwiftUI

struct ApprovalsView: View {
    @Environment(AuthViewModel.self) private var auth
    @State var viewModel = AdminViewModel()
    @State private var rejecting: Activity?
    @State private var reason = ""

    @State private var tab = 0          // 0 listings, 1 events, 2 roles

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                HStack(spacing: Theme.spacingS) {
                    ChipView(title: "Listings (\(viewModel.pendingActivities.count))", isSelected: tab == 0) { tab = 0 }
                    ChipView(title: "Events (\(viewModel.pendingEvents.count))", isSelected: tab == 1) { tab = 1 }
                    ChipView(title: "Roles (\(viewModel.pendingApplications.count))", isSelected: tab == 2) { tab = 2 }
                }

                if tab == 0 {
                    if viewModel.pendingActivities.isEmpty { empty }
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 320), alignment: .top)], spacing: Theme.spacingM) {
                        ForEach(viewModel.pendingActivities) { activity in
                            card(type: "Listing", title: activity.title, subtitle: activity.providerName + " · " + activity.category + " · " + activity.price.bhdText, details: activity.summary) {
                                NavigationLink("View listing") {
                                    ContentUnavailableView("Coming soon", systemImage: "hammer")   // ActivityDetailsView(activity: activity)
                                }
                                .buttonStyle(.huwa(.outline, fullWidth: false))
                            } onApprove: {
                                run { try viewModel.review(activity: activity, approve: true, note: nil, admin: $0) }
                            } onReject: {
                                rejecting = activity
                                reason = ""
                            }
                        }
                    }
                } else if tab == 1 {
                    if viewModel.pendingEvents.isEmpty { empty }
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 320), alignment: .top)], spacing: Theme.spacingM) {
                        ForEach(viewModel.pendingEvents) { event in
                            card(type: "Event", title: event.title, subtitle: event.hostName + " · " + event.date.shortDateTimeText, details: event.details) {
                                EmptyView()
                            } onApprove: {
                                run { try viewModel.review(event: event, approve: true, note: nil, admin: $0) }
                            } onReject: {
                                run { try viewModel.review(event: event, approve: false, note: "Does not follow the community rules", admin: $0) }
                            }
                        }
                    }
                } else {
                    if viewModel.pendingApplications.isEmpty { empty }
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 320), alignment: .top)], spacing: Theme.spacingM) {
                        ForEach(viewModel.pendingApplications) { request in
                            card(type: request.requestedRole.rawValue, title: request.userName, subtitle: request.displayName, details: request.details) {
                                EmptyView()
                            } onApprove: {
                                runAsync { try await viewModel.review(application: request, approve: true, note: nil, admin: $0) }
                            } onReject: {
                                runAsync { try await viewModel.review(application: request, approve: false, note: "Not enough details", admin: $0) }
                            }
                        }
                    }
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .navigationTitle("Approvals")
        .onAppear { viewModel.startListening() }
        .errorAlert($viewModel.errorMessage)
        .alert("Why are you rejecting it?", isPresented: Binding(get: { rejecting != nil }, set: { if !$0 { rejecting = nil } })) {
            TextField("Note to provider", text: $reason)
            Button("Reject", role: .destructive) {
                if let activity = rejecting, !reason.isEmpty {
                    run { try viewModel.review(activity: activity, approve: false, note: reason, admin: $0) }
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("The provider sees this note so they can fix the listing.")
        }
    }

    var empty: some View {
        ContentUnavailableView("All caught up", systemImage: "checkmark.seal")
    }

    
    func card<Extra: View>(type: String, title: String, subtitle: String, details: String, @ViewBuilder extra: () -> Extra, onApprove: @escaping () -> Void, onReject: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: Theme.spacingS) {
            StatusBadge(text: type, color: Theme.ink, background: Theme.sand)
            Text(title)
                .font(.headline)
                .foregroundStyle(Theme.ink)
            Text(subtitle)
                .font(.footnote)
                .foregroundStyle(Theme.ink2)
            Text(details)
                .font(.subheadline)
                .foregroundStyle(Theme.ink)
                .lineLimit(3)
            extra()
            HStack(spacing: Theme.spacingS) {
                Button("Reject", action: onReject)
                    .buttonStyle(.huwa(.outline))
                Button("Approve", action: onApprove)
                    .buttonStyle(.huwa(.primary))
            }
        }
        .huwaCard()
        .overlay(RoundedRectangle(cornerRadius: Theme.cornerRadius).stroke(Theme.line))
    }

    func run(_ action: (AppUser) throws -> Void) {
        guard let admin = auth.profile else { return }
        do {
            try action(admin)
        } catch {
            viewModel.errorMessage = error.localizedDescription
        }
    }

    func runAsync(_ action: @escaping (AppUser) async throws -> Void) {
        guard let admin = auth.profile else { return }
        Task {
            do {
                try await action(admin)
            } catch {
                viewModel.errorMessage = error.localizedDescription
            }
        }
    }
}

#Preview {
    NavigationStack {
        ApprovalsView(viewModel: .preview)
    }
    .environment(AuthViewModel.preview(4))
}
