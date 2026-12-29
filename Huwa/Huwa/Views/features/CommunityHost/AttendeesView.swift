//
//  AttendeesView.swift
//

import SwiftUI

struct AttendeesView: View {
    @Environment(AuthViewModel.self) private var auth
    @State var viewModel = EventsViewModel()
    @State private var selectedEventId: String?
    @State private var searchText = ""
    @State private var updateText = ""
    @State private var showAnnouncement = false
    @State private var showScanner = false
    @State private var checkedIn: Set<String> = []      // scanned their ticket

    var myEvents: [CommunityEvent] {
        viewModel.events(hostedBy: auth.profile?.id ?? "").filter { $0.status != .cancelled }
    }

    var selected: CommunityEvent? {
        myEvents.first { $0.id == selectedEventId } ?? myEvents.first
    }

    var shownAttendees: [AppUser] {
        viewModel.attendees.filter { searchText.isEmpty || ($0.firstName + " " + $0.lastName).localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                if myEvents.isEmpty {
                    ContentUnavailableView("No events yet", systemImage: "calendar")
                }
                if let event = selected {
                    Menu {
                        ForEach(myEvents) { item in
                            Button(item.title) { selectedEventId = item.id }
                        }
                    } label: {
                        Label(event.title + " · " + event.date.shortDateText, systemImage: "chevron.down")
                            .font(.subheadline.weight(.medium))
                    }

                    HStack {
                        stat("\(event.attendeeIds.count)", "Going")
                        stat("\(checkedIn.count)", "Checked in")
                        stat("\(max(0, event.capacity - event.attendeeIds.count))", "Spots left")
                    }
                    .huwaCard()

                    Button("Scan tickets", systemImage: "qrcode.viewfinder") {
                        showScanner = true
                    }
                    .buttonStyle(.huwa(.outline))
                    .sheet(isPresented: $showScanner) {
                        TicketScannerView(event: event, attendees: viewModel.attendees, checkedIn: checkedIn) { id in
                            checkedIn.insert(id)
                        }
                    }

                    Button("Send announcement", systemImage: "megaphone") {
                        updateText = ""
                        showAnnouncement = true
                    }
                    .buttonStyle(.huwa(.primary))

                    SearchBar(text: $searchText, prompt: "Search attendees")

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 320), alignment: .top)], spacing: Theme.spacingM) {
                        ForEach(shownAttendees) { user in
                            NavigationLink {
                                ProfileLoaderView(userId: user.id)
                            } label: {
                            HStack(spacing: 12) {
                                AvatarView(initials: String(user.firstName.prefix(1) + user.lastName.prefix(1)), size: 40)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(user.firstName + " " + user.lastName)
                                        .font(.headline)
                                        .foregroundStyle(Theme.ink)
                                    Text(user.homeArea)
                                        .font(.caption)
                                        .foregroundStyle(Theme.ink2)
                                }
                                Spacer()
                                if checkedIn.contains(user.id) {
                                    StatusBadge(text: "Checked in", color: Theme.success, background: Theme.successBackground)
                                } else {
                                    // The same code the attendee sees under their QR
                                    Text(event.ticketCode(for: user.id))
                                        .font(.caption.monospaced().weight(.semibold))
                                        .foregroundStyle(Theme.brown)
                                }
                            }
                            .huwaCard(padding: 12)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .navigationTitle("Attendees")
        .onAppear { viewModel.startListening() }
        .task(id: selected?.id) {
            if let event = selected {
                checkedIn = await EventCheckIn.load(eventId: event.id)
            }
        }
        .task(id: selected?.attendeeIds) {
            if let event = selected {
                await viewModel.loadAttendees(of: event)
            }
        }
        .errorAlert($viewModel.errorMessage)
        .sheet(isPresented: $showAnnouncement) {
            if let event = selected {
                announcementSheet(event)
                    .presentationDetents([.medium])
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
        }
        .frame(maxWidth: .infinity)
    }

    func announcementSheet(_ event: CommunityEvent) -> some View {
        VStack(alignment: .leading, spacing: Theme.spacingM) {
            Text("Message all \(event.attendeeIds.count) attendees")
                .font(.title3.bold())
            TextField("Write your announcement…", text: $updateText, axis: .vertical)
                .lineLimit(3...6)
                .padding(14)
                .background(Theme.card, in: .rect(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.line))
            Text("Everyone going gets a notification.")
                .font(.caption)
                .foregroundStyle(Theme.ink2)
            Button("Send announcement") { sendUpdate(event) }
                .buttonStyle(.huwa(.primary))
                .disabled(updateText.isEmpty)
        }
        .padding()
        .huwaScreenBackground()
    }

    func sendUpdate(_ event: CommunityEvent) {
        do {
            try viewModel.sendUpdate(updateText, to: event)
            updateText = ""
            showAnnouncement = false
        } catch {
            viewModel.errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    NavigationStack {
        AttendeesView(viewModel: .preview)
    }
    .environment(AuthViewModel.preview(2))
}
