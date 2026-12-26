//
//  HostHomeView.swift
//

import SwiftUI

struct HostHomeView: View {
    @Environment(AuthViewModel.self) private var auth
    @State var viewModel = EventsViewModel()
    @State private var eventToCancel: CommunityEvent?
    @State private var errorMessage: String?

    var myEvents: [CommunityEvent] {
        viewModel.events(hostedBy: auth.profile?.id ?? "")
    }

    var upcoming: [CommunityEvent] {
        myEvents.filter { $0.date > Date() && $0.status == .approved }.sorted { $0.date < $1.date }
    }

    var pending: [CommunityEvent] {
        myEvents.filter { $0.status == .pending }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                if let user = auth.profile {
                    header(user)
                }

                HStack {
                    stat("\(upcoming.count)", "Upcoming events")
                    stat("\(upcoming.map { $0.attendeeIds.count }.reduce(0, +))", "Attendees so far")
                    stat("\(pending.count)", "Waiting approval")
                }
                .huwaCard()

                NavigationLink {
                    CreateEventView()
                } label: {
                    Label("Create community event", systemImage: "plus")
                }
                .buttonStyle(.huwa(.primary))

                ForEach(pending) { event in
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(event.title)
                                .font(.headline)
                            Text("Waiting for admin approval")
                                .font(.footnote)
                        }
                    } icon: {
                        Image(systemName: "hourglass")
                    }
                    .foregroundStyle(Theme.ink)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.warningBackground, in: .rect(cornerRadius: Theme.cornerRadius))
                }

                SectionHeader(title: "Your upcoming events")
                if upcoming.isEmpty {
                    Text("No live events yet.")
                        .foregroundStyle(Theme.ink2)
                }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 320), alignment: .top)], spacing: Theme.spacingM) {
                    ForEach(upcoming) { event in
                        eventCard(event)
                    }
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .onAppear { viewModel.startListening() }
        .errorAlert($viewModel.errorMessage)
        .errorAlert($errorMessage)
        .confirmationDialog("Cancel this event? Everyone going will be told.", isPresented: Binding(get: { eventToCancel != nil }, set: { if !$0 { eventToCancel = nil } }), titleVisibility: .visible) {
            Button("Cancel event", role: .destructive) {
                if let event = eventToCancel {
                    cancel(event)
                }
            }
        }
    }



    func header(_ user: AppUser) -> some View {
        HStack(spacing: 12) {
            NavigationLink {
                ContentUnavailableView("Coming soon", systemImage: "hammer")   // Abdulaziz: ProfileView()
            } label: {
                AvatarView(initials: String(user.firstName.prefix(1) + user.lastName.prefix(1)), size: 52)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("Hi, " + user.firstName)
                    .font(.title2.bold())
                    .foregroundStyle(Theme.ink)
                if let name = user.businessName {
                    Text(name)
                        .font(.footnote)
                        .foregroundStyle(Theme.ink2)
                }
                StatusBadge(text: user.role.rawValue, color: .white, background: Theme.brown)
            }
            Spacer()
            IconCircleButton(systemImage: "rectangle.portrait.and.arrow.right", label: "Log out") {
                do {
                    try auth.signOut()
                } catch {
                    errorMessage = error.localizedDescription
                }
            }
        }
    }

    func stat(_ value: String, _ title: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.title2.bold())
                .foregroundStyle(Theme.ink)
            Text(title)
                .font(.caption)
                .foregroundStyle(Theme.ink2)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    func eventCard(_ event: CommunityEvent) -> some View {
        VStack(alignment: .leading, spacing: Theme.spacingS) {
            HStack(spacing: 12) {
                DateBox(date: event.date)
                VStack(alignment: .leading, spacing: 4) {
                    Text(event.title)
                        .font(.headline)
                        .foregroundStyle(Theme.ink)
                    StatusBadge(text: "Approved · Live", color: Theme.success, background: Theme.successBackground)
                }
            }
            ProgressBar(value: Double(event.attendeeIds.count) / Double(max(event.capacity, 1)))
            Text("\(event.attendeeIds.count)/\(event.capacity) going")
                .font(.footnote)
                .foregroundStyle(Theme.ink2)
            HStack(spacing: Theme.spacingS) {
                NavigationLink("Edit") {
                    CreateEventView(event: event, viewModel: viewModel)
                }
                .buttonStyle(.huwa(.outline, fullWidth: false))
                Button("Cancel") { eventToCancel = event }
                    .buttonStyle(.huwa(.outline, fullWidth: false))
            }
        }
        .huwaCard()
        .overlay(RoundedRectangle(cornerRadius: Theme.cornerRadius).stroke(Theme.line))
    }

    func cancel(_ event: CommunityEvent) {
        do {
            try viewModel.cancel(event)
        } catch {
            viewModel.errorMessage = error.localizedDescription
        }
    }
}


struct DateBox: View {
    let date: Date

    var body: some View {
        VStack(spacing: 0) {
            Text(date.formatted(.dateTime.month(.abbreviated)).uppercased())
                .font(.caption2.weight(.bold))
                .foregroundStyle(Theme.caramel)
            Text(date.formatted(.dateTime.day()))
                .font(.title2.bold())
                .foregroundStyle(Theme.ink)
        }
        .frame(width: 52, height: 52)
        .background(Theme.card, in: .rect(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.line))
    }
}

#Preview {
    NavigationStack {
        HostHomeView(viewModel: .preview)
    }
    .environment(AuthViewModel.preview(2))
}
