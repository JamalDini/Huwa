//
//  SuperAdminToolsView.swift
//  Huwa
//

import SwiftUI

struct BroadcastView: View {
    @Environment(AuthViewModel.self) private var auth
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = SuperAdminViewModel()
    @State private var audience: UserRole?          // nil = everyone
    @State private var title = ""
    @State private var message = ""
    @State private var isConfirming = false
    @State private var isSending = false
    @State private var sentCount: Int?

    var canSend: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty && !message.trimmingCharacters(in: .whitespaces).isEmpty && !isSending
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                Text("SEND TO")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.ink2)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Theme.spacingS) {
                        ChipView(title: "Everyone", isSelected: audience == nil) { audience = nil }
                        ForEach(UserRole.allCases, id: \.self) { role in
                            ChipView(title: role.rawValue, isSelected: audience == role) { audience = role }
                        }
                    }
                }
                HuwaTextField(title: "Title", text: $title, prompt: "e.g. Huwa maintenance on Friday")
                Text("Message")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Theme.ink)
                TextField("What do you want to tell them?", text: $message, axis: .vertical)
                    .lineLimit(4...8)
                    .padding(12)
                    .background(Theme.card, in: .rect(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.line))

                if let sentCount {
                    Label("Sent to \(sentCount) " + (sentCount == 1 ? "person" : "people") + ".", systemImage: "checkmark.circle.fill")
                        .foregroundStyle(Theme.success)
                }

                Button(isSending ? "Sending…" : "Send announcement", systemImage: "megaphone") {
                    isConfirming = true
                }
                .buttonStyle(.huwa(.primary))
                .disabled(!canSend)
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .navigationTitle("Send announcement")
        .navigationBarTitleDisplayMode(.inline)
        .errorAlert($viewModel.errorMessage)
        .alert("Send to " + (audience?.rawValue ?? "everyone") + "?", isPresented: $isConfirming) {
            Button("Send") { send() }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Everyone in this group gets it in Notifications.")
        }
    }

    func send() {
        guard let admin = auth.profile else { return }
        isSending = true
        Task {
            do {
                sentCount = try await viewModel.broadcast(title: title, message: message, to: audience, admin: admin)
                title = ""
                message = ""
            } catch {
                viewModel.errorMessage = error.localizedDescription
            }
            isSending = false
        }
    }
}

struct AdminAuditView: View {
    @State private var viewModel = SuperAdminViewModel()
    @State private var adminName: String?           // nil = all admins

    var shownLog: [AdminAction] {
        viewModel.fullLog.filter { adminName == nil || $0.adminName == adminName }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Theme.spacingS) {
                        ChipView(title: "All admins", isSelected: adminName == nil) { adminName = nil }
                        ForEach(viewModel.adminNames, id: \.self) { name in
                            ChipView(title: name, isSelected: adminName == name) { adminName = name }
                        }
                    }
                }
                Text("\(shownLog.count) actions")
                    .font(.caption)
                    .foregroundStyle(Theme.ink2)
                if shownLog.isEmpty {
                    ContentUnavailableView("No admin actions", systemImage: "list.bullet.clipboard")
                }
                ForEach(shownLog) { action in
                    HStack(alignment: .top, spacing: 12) {
                        AvatarView(initials: String(action.adminName.prefix(2)).uppercased(), size: 36)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(action.adminName)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Theme.ink)
                            Text(action.text)
                                .font(.subheadline)
                                .foregroundStyle(Theme.ink)
                            Text(action.date.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption)
                                .foregroundStyle(Theme.ink3)
                        }
                        Spacer(minLength: 0)
                    }
                    .huwaCard(padding: 12)
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .navigationTitle("Admin activity")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { viewModel.startListening() }
        .onDisappear { viewModel.stopListening() }
    }
}

struct PublishedContentView: View {
    @Environment(AuthViewModel.self) private var auth
    @State private var viewModel = SuperAdminViewModel()
    @State private var showEvents = false
    @State private var activityToHide: Activity?
    @State private var eventToHide: CommunityEvent?
    @State private var reason = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                HStack(spacing: Theme.spacingS) {
                    ChipView(title: "Listings (\(viewModel.liveActivities.count))", isSelected: !showEvents) { showEvents = false }
                    ChipView(title: "Events (\(viewModel.liveEvents.count))", isSelected: showEvents) { showEvents = true }
                }
                Label("Unpublish hides it from explorers. The owner gets the reason and can fix it and send it for review again.", systemImage: "info.circle")
                    .font(.caption)
                    .foregroundStyle(Theme.ink2)

                if showEvents {
                    ForEach(viewModel.liveEvents) { event in
                        contentRow(event.title, event.hostName + " · " + event.date.formatted(date: .abbreviated, time: .shortened), symbol: event.symbol) {
                            eventToHide = event
                        }
                    }
                } else {
                    ForEach(viewModel.liveActivities) { activity in
                        contentRow(activity.title, activity.providerName + " · " + activity.area, symbol: activity.symbol) {
                            activityToHide = activity
                        }
                    }
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .navigationTitle("Published")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { viewModel.startListening() }
        .onDisappear { viewModel.stopListening() }
        .errorAlert($viewModel.errorMessage)
        .alert("Unpublish " + (activityToHide?.title ?? eventToHide?.title ?? "") + "?",
               isPresented: Binding(get: { activityToHide != nil || eventToHide != nil },
                                    set: { if !$0 { activityToHide = nil; eventToHide = nil } })) {
            TextField("Reason (the owner will see it)", text: $reason)
            Button("Unpublish", role: .destructive) { unpublish() }
            Button("Cancel", role: .cancel) { reason = "" }
        } message: {
            Text(eventToHide != nil ? "People going will be told the event is cancelled." : "It will be hidden from Discover and the map.")
        }
    }

    func contentRow(_ title: String, _ subtitle: String, symbol: String, action: @escaping () -> Void) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .foregroundStyle(Theme.brown)
                .frame(width: 40, height: 40)
                .background(Theme.sand, in: .rect(cornerRadius: Theme.smallCornerRadius))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(Theme.ink2)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            Button("Unpublish", action: action)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.error)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .overlay(Capsule().strokeBorder(Theme.error))
                .fixedSize()
        }
        .huwaCard(padding: 12)
    }

    func unpublish() {
        guard let admin = auth.profile else { return }
        let text = reason.trimmingCharacters(in: .whitespaces).isEmpty ? "It doesn't follow Huwa's rules." : reason
        do {
            if let activity = activityToHide {
                try viewModel.unpublish(activity, reason: text, admin: admin)
            } else if let event = eventToHide {
                try viewModel.unpublish(event, reason: text, admin: admin)
            }
        } catch {
            viewModel.errorMessage = error.localizedDescription
        }
        reason = ""
        activityToHide = nil
        eventToHide = nil
    }
}

struct BookingsAdminView: View {
    @Environment(AuthViewModel.self) private var auth
    @State private var viewModel = SuperAdminViewModel()
    @State private var searchText = ""
    @State private var bookingToCancel: Booking?
    @State private var reason = ""

    var shown: [Booking] {
        viewModel.upcomingBookings.filter {
            searchText.isEmpty || ($0.userName + " " + $0.activityTitle + " " + $0.reference).localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                SearchBar(text: $searchText, prompt: "Name, activity or booking code")
                Text("\(shown.count) upcoming bookings")
                    .font(.caption)
                    .foregroundStyle(Theme.ink2)
                if shown.isEmpty {
                    ContentUnavailableView("No upcoming bookings", systemImage: "ticket")
                }
                ForEach(shown) { booking in
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(booking.activityTitle)
                                .font(.headline)
                                .foregroundStyle(Theme.ink)
                                .lineLimit(1)
                            Text(booking.userName + " · \(booking.participants) " + (booking.participants == 1 ? "person" : "people"))
                                .font(.subheadline)
                                .foregroundStyle(Theme.ink2)
                            Text(booking.date.formatted(date: .abbreviated, time: .shortened) + " · " + booking.reference)
                                .font(.caption.monospaced())
                                .foregroundStyle(Theme.ink3)
                        }
                        Spacer(minLength: 8)
                        Button("Cancel") { bookingToCancel = booking }
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Theme.error)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .overlay(Capsule().strokeBorder(Theme.error))
                            .fixedSize()
                    }
                    .huwaCard(padding: 12)
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .navigationTitle("Bookings")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { viewModel.startListening() }
        .onDisappear { viewModel.stopListening() }
        .errorAlert($viewModel.errorMessage)
        .alert("Cancel " + (bookingToCancel?.userName ?? "") + "'s booking?",
               isPresented: Binding(get: { bookingToCancel != nil }, set: { if !$0 { bookingToCancel = nil } })) {
            TextField("Reason (they will see it)", text: $reason)
            Button("Cancel booking", role: .destructive) { cancel() }
            Button("Keep it", role: .cancel) { reason = "" }
        } message: {
            Text("The seats go back, and the user and the provider are told.")
        }
    }

    func cancel() {
        guard let admin = auth.profile, let booking = bookingToCancel else { return }
        let text = reason.trimmingCharacters(in: .whitespaces).isEmpty ? "Cancelled by Huwa support." : reason
        Task {
            do {
                try await viewModel.cancel(booking, reason: text, admin: admin)
            } catch {
                viewModel.errorMessage = error.localizedDescription
            }
        }
        reason = ""
        bookingToCancel = nil
    }
}

struct AdjustPointsView: View {
    let user: AppUser
    @Environment(AuthViewModel.self) private var auth
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = SuperAdminViewModel()
    @State private var amount = 50
    @State private var reason = ""

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                Text(user.firstName + " " + user.lastName + " has \(user.points) pts.")
                    .foregroundStyle(Theme.ink)
                HStack {
                    Text((amount > 0 ? "+" : "") + "\(amount) pts")
                        .font(.title3.bold())
                        .foregroundStyle(amount < 0 ? Theme.error : Theme.success)
                    Spacer()
                    Stepper("Amount", value: $amount, in: -1000...1000, step: 10)
                        .labelsHidden()
                }
                .huwaCard()
                HuwaTextField(title: "Reason", text: $reason, prompt: "e.g. Attendance was not saved")
                Text("New total: \(max(0, user.points + amount)) pts")
                    .font(.caption)
                    .foregroundStyle(Theme.ink2)
                Spacer()
                Button("Save") { save() }
                    .buttonStyle(.huwa(.primary))
                    .disabled(amount == 0 || reason.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding()
            .huwaScreenBackground()
            .navigationTitle("Adjust points")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .errorAlert($viewModel.errorMessage)
        }
    }

    func save() {
        guard let admin = auth.profile else { return }
        do {
            try viewModel.adjustPoints(user, by: amount, reason: reason, admin: admin)
            dismiss()
        } catch {
            viewModel.errorMessage = error.localizedDescription
        }
    }
}

#Preview("Announcement") {
    NavigationStack { BroadcastView() }
        .environment(AuthViewModel.preview(4))
}


