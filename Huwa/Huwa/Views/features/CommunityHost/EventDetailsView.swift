//
//  EventDetailsView.swift
//

import SwiftUI

struct EventDetailsView: View {
    let event: CommunityEvent
    var viewModel: EventsViewModel
    @Environment(AuthViewModel.self) private var auth
    @State private var errorMessage: String?
    @State private var showLeave = false
    @State private var showPayment = false

    var current: CommunityEvent {
        viewModel.events.first { $0.id == event.id } ?? event
    }

    var isGoing: Bool {
        guard let id = auth.profile?.id else { return false }
        return current.attendeeIds.contains(id)
    }

    // Past events and the host's own event have no Join/Leave button.
    var canJoinOrLeave: Bool {
        current.date > Date() && current.hostId != auth.profile?.id
    }

    var spotsLeft: Int {
        max(0, current.capacity - current.attendeeIds.count)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                RemoteImage(urlString: current.imageURL, symbol: current.symbol, height: 220)
                    .clipShape(.rect(cornerRadius: Theme.cornerRadius))

                HStack {
                    StatusBadge(text: "Community event", color: Theme.ink, background: Theme.sand)
                    StatusBadge(text: current.category, color: Theme.ink, background: Theme.sand)
                }
                Text(current.title)
                    .font(.largeTitle.bold())
                    .foregroundStyle(Theme.ink)

                NavigationLink {
                    ProfileLoaderView(userId: current.hostId)
                } label: {
                    HStack(spacing: 12) {
                        AvatarView(initials: String(current.hostName.prefix(2)).uppercased())
                        VStack(alignment: .leading, spacing: 2) {
                            Text(current.hostName)
                                .font(.headline)
                                .foregroundStyle(Theme.ink)
                            Text("Community Host")
                                .font(.footnote)
                                .foregroundStyle(Theme.ink2)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundStyle(Theme.ink3)
                    }
                    .huwaCard(padding: 12)
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: Theme.spacingM) {
                    row("calendar", "When", current.date.formatted(date: .complete, time: .shortened))
                    row("mappin.and.ellipse", "Where", current.locationName)
                    row("tag", "Price", current.ticketPrice == 0 ? "Free · RSVP required" : current.ticketPrice.bhdText)
                }
                .huwaCard()

                HStack {
                    Text("\(current.attendeeIds.count) going")
                        .font(.headline)
                    Spacer()
                    StatusBadge(text: spotsLeft == 0 ? "Full" : "\(spotsLeft) spots left", color: spotsLeft == 0 ? Theme.error : Theme.warning)
                }

                if isGoing, let id = auth.profile?.id {
                    VStack(spacing: 8) {
                        Label("You're going! We'll send you updates from the host.", systemImage: "checkmark.circle.fill")
                            .font(.subheadline)
                            .foregroundStyle(Theme.success)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Divider()
                        Text(current.ticketPrice > 0 ? "Your ticket" : "Your entry pass")
                            .font(.caption)
                            .foregroundStyle(Theme.ink2)
                        qrCodeImage(current.ticketCode(for: id))
                            .interpolation(.none)                // keeps the QR sharp
                            .resizable()
                            .scaledToFit()
                            .frame(width: 180, height: 180)
                            .padding(10)
                            .background(.white, in: .rect(cornerRadius: 12))
                            .accessibilityLabel("Ticket QR code")
                        Text(current.ticketCode(for: id))      // backup if the QR can't be scanned
                            .font(.footnote.monospaced().weight(.semibold))
                            .foregroundStyle(Theme.ink)
                            .textSelection(.enabled)
                        Text("Show this QR code to the host at the event.")
                            .font(.caption)
                            .foregroundStyle(Theme.ink2)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.successBackground, in: .rect(cornerRadius: Theme.cornerRadius))
                }

                SectionHeader(title: "About")
                Text(current.details)
                    .foregroundStyle(Theme.ink2)

                if !current.whatToBring.isEmpty {
                    SectionHeader(title: "What to bring")
                    ForEach(current.whatToBring, id: \.self) { item in
                        Label(item, systemImage: "checkmark.circle")
                            .foregroundStyle(Theme.ink)
                    }
                }

                if let update = current.hostUpdate {
                    SectionHeader(title: "Updates from the host")
                    Label(update, systemImage: "megaphone")
                        .huwaCard()
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(current.ticketPrice == 0 ? "Free" : current.ticketPrice.bhdText)
                        .font(.title3.bold())
                    Text("\(spotsLeft) spots left")
                        .font(.caption)
                        .foregroundStyle(Theme.ink2)
                }
                Spacer()
                if !canJoinOrLeave {
                    Text(current.date <= Date() ? "This event has ended" : "Your event")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.ink2)
                } else {
                Button(isGoing ? "Leave event" : (current.ticketPrice > 0 ? "Buy ticket" : "Join event")) {
                    if isGoing {
                        showLeave = true
                    } else if current.ticketPrice > 0 {
                        showPayment = true
                    } else {
                        toggleJoin()
                    }
                }
                .buttonStyle(.huwa(isGoing ? .outline : .primary))
                .frame(width: 200)
                .disabled(!isGoing && spotsLeft == 0)
                }
            }
            .padding()
            .background(Theme.card)
        }
        .errorAlert($errorMessage)
        .sheet(isPresented: $showPayment) {
            PaymentView(amount: current.ticketPrice) {
                toggleJoin()
            }
        }
        .confirmationDialog("Leave this event?", isPresented: $showLeave, titleVisibility: .visible) {
            Button("Leave event", role: .destructive) { toggleJoin() }
        } message: {
            if current.ticketPrice > 0 {
                Text("Your ticket will be refunded.")
            }
        }
    }

    func row(_ icon: String, _ title: String, _ value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(Theme.brown)
                .frame(width: 36, height: 36)
                .background(Theme.sand, in: .rect(cornerRadius: Theme.smallCornerRadius))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(Theme.ink2)
                Text(value)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.ink)
            }
        }
    }

    func toggleJoin() {
        guard let id = auth.profile?.id else { return }
        do {
            try viewModel.toggleJoin(current, userId: id)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

extension CommunityEvent {
    func ticketCode(for userId: String) -> String {
        "EVT-" + String(id.prefix(4)).uppercased() + "-" + String(userId.suffix(4)).uppercased()
    }
}

#Preview {
    NavigationStack {
        EventDetailsView(event: SampleData.cleanUp, viewModel: .preview)
    }
    .environment(AuthViewModel.preview(0))
}
