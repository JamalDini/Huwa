//
//  ProviderBookingsView.swift
//

import SwiftUI

struct ProviderBookingsView: View {
    @Environment(AuthViewModel.self) private var auth
    @State var viewModel = ProviderViewModel()
    @State private var showPast = false
    @State private var selectedSessionId: String?
    @State private var isPickerOpen = false
    @State private var showScanner = false

    struct SessionGroup: Identifiable {
        let id: String
        let title: String
        let date: Date
        let bookings: [Booking]

        var checkedIn: Int { bookings.filter { $0.status == .completed }.count }
        var expected: Int { bookings.filter { $0.status == .confirmed || $0.status == .completed }.count }
    }

    var selected: SessionGroup? {
        groups.first { $0.id == selectedSessionId } ?? groups.first
    }

    var groups: [SessionGroup] {
        Dictionary(grouping: shownBookings, by: { $0.sessionId })
            .compactMap { id, list in
                guard let first = list.first else { return nil }
                return SessionGroup(id: id, title: first.activityTitle, date: first.date, bookings: list)
            }
            .sorted { showPast ? $0.date > $1.date : $0.date < $1.date }
    }

    var shownBookings: [Booking] {
        viewModel.myBookings
            .filter { showPast ? $0.date < Date() : $0.date >= Date() }
            .sorted { showPast ? $0.date > $1.date : $0.date < $1.date }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                HStack(spacing: Theme.spacingS) {
                    ChipView(title: "Upcoming", isSelected: !showPast) { showPast = false }
                    ChipView(title: "Past", isSelected: showPast) { showPast = true }
                }

                if shownBookings.isEmpty {
                    ContentUnavailableView("No bookings", systemImage: "ticket")
                }
                if let group = selected {
            
                    Button {
                        withAnimation(.snappy) { isPickerOpen.toggle() }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "calendar")
                                .foregroundStyle(Theme.brown)
                            Text(group.title)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Theme.ink)
                                .lineLimit(1)
                            Spacer(minLength: 8)
                            Text(shortDate(group.date))
                                .font(.subheadline)
                                .foregroundStyle(Theme.ink2)
                                .lineLimit(1)
                            Image(systemName: isPickerOpen ? "chevron.up" : "chevron.down")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(Theme.ink2)
                        }
                        .padding(12)
                        .background(Theme.card, in: .rect(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.line))
                    }
                    .buttonStyle(.plain)

                    if isPickerOpen {
                        VStack(spacing: 0) {
                            ForEach(groups) { item in
                                Button {
                                    selectedSessionId = item.id
                                    withAnimation(.snappy) { isPickerOpen = false }
                                } label: {
                                    HStack(spacing: 8) {
                                        Image(systemName: "checkmark")
                                            .font(.footnote.weight(.bold))
                                            .foregroundStyle(Theme.brown)
                                            .opacity(item.id == group.id ? 1 : 0)
                                        Text(item.title)
                                            .font(.subheadline)
                                            .foregroundStyle(Theme.ink)
                                            .lineLimit(1)
                                        Spacer(minLength: 8)
                                        Text(shortDate(item.date))
                                            .font(.subheadline)
                                            .foregroundStyle(Theme.ink2)
                                            .lineLimit(1)
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 11)
                                    .contentShape(.rect)
                                }
                                .buttonStyle(.plain)
                                if item.id != groups.last?.id {
                                    Divider()
                                }
                            }
                        }
                        .background(Theme.card, in: .rect(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.line))
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }

                    HStack {
                        stat("\(group.expected)", "Booked")
                        stat("\(group.checkedIn)", "Checked in")
                    }
                    .huwaCard()

                    if Calendar.current.isDateInToday(group.date) {
                        Button("Scan booking", systemImage: "qrcode.viewfinder") {
                            showScanner = true
                        }
                        .buttonStyle(.huwa(.primary))
                    }

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 320), alignment: .top)], spacing: Theme.spacingM) {
                        ForEach(sortedBookings(group.bookings)) { booking in
                            bookingCard(booking)
                                .opacity(booking.status == .cancelled ? 0.55 : 1)
                        }
                    }
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .navigationTitle("Bookings")
        .onAppear {
            if let id = auth.profile?.id {
                viewModel.startListening(providerId: id)
            }
        }
        .errorAlert($viewModel.errorMessage)
        .onChange(of: showPast) {
            selectedSessionId = nil
            isPickerOpen = false
        }
        .sheet(isPresented: $showScanner) {
            BookingScannerView(viewModel: viewModel, presetSessionId: selected?.id)
        }
    }

    func shortDate(_ date: Date) -> String {
        date.formatted(.dateTime.day().month(.abbreviated).hour().minute())
    }

    func sortedBookings(_ list: [Booking]) -> [Booking] {
        list.sorted { a, b in
            let aCancelled = a.status == .cancelled
            let bCancelled = b.status == .cancelled
            if aCancelled != bCancelled {
                return bCancelled
            }
            return a.userName < b.userName
        }
    }

    func stat(_ value: String, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.title2.bold())
                .foregroundStyle(Theme.ink)
            Text(label)
                .font(.caption)
                .foregroundStyle(Theme.ink2)
        }
        .frame(maxWidth: .infinity)
    }

    func bookingCard(_ booking: Booking) -> some View {
        VStack(alignment: .leading, spacing: Theme.spacingS) {
            HStack(spacing: 12) {
                AvatarView(initials: initials(booking.userName), size: 40)
                VStack(alignment: .leading, spacing: 2) {
                    Text(booking.userName)
                        .font(.headline)
                        .foregroundStyle(Theme.ink)
                    Text("\(booking.participants) " + (booking.participants == 1 ? "person" : "people") + " · " + booking.reference)
                        .font(.footnote)
                        .foregroundStyle(Theme.ink2)
                }
                Spacer()
                StatusBadge(text: booking.status.rawValue, color: color(booking.status))
            }
            HStack(spacing: Theme.spacingS) {
                if booking.status == .confirmed && (booking.date < Date() || Calendar.current.isDateInToday(booking.date)) {
                    Button("Mark attended") { setStatus(booking, .completed) }
                        .buttonStyle(.huwa(.primary, fullWidth: false))
                }
                if (booking.status == .confirmed || booking.status == .waitlisted) && booking.date > Date() {
                    Button("Cancel") { setStatus(booking, .cancelled) }
                        .buttonStyle(.huwa(.outline, fullWidth: false))
                }
            }
        }
        .huwaCard()
        .overlay(RoundedRectangle(cornerRadius: Theme.cornerRadius).stroke(Theme.line))
    }

    func initials(_ name: String) -> String {
        String(name.split(separator: " ").compactMap { $0.first }.prefix(2))
    }

    func color(_ status: BookingStatus) -> Color {
        switch status {
        case .confirmed, .completed: return Theme.success
        case .pending, .waitlisted: return Theme.warning
        case .cancelled: return Theme.error
        }
    }

    func setStatus(_ booking: Booking, _ status: BookingStatus) {
        Task {
            do {
                try await viewModel.setStatus(booking, to: status)
            } catch {
                viewModel.errorMessage = error.localizedDescription
            }
        }
    }
}

#Preview {
    NavigationStack {
        ProviderBookingsView(viewModel: .preview)
    }
    .environment(AuthViewModel.preview(3))
}
