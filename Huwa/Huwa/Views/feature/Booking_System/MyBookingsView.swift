//
//  MyBookingsView.swift
//

import SwiftUI

struct MyBookingsView: View {
    @Environment(AuthViewModel.self) private var auth
    @State var viewModel = BookingViewModel()
    @State private var showPast = false
    @State private var bookingToCancel: Booking?

    var shownBookings: [Booking] {
        viewModel.myBookings
            .filter { showPast ? $0.date < Date() : $0.date >= Date() }
            .sorted { showPast ? $0.date > $1.date : $0.date < $1.date }
    }

    
    var nextBooking: Booking? {
        viewModel.myBookings
            .filter { $0.date >= Date() && $0.status == .confirmed }
            .min { $0.date < $1.date }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                HStack(spacing: Theme.spacingS) {
                    ChipView(title: "Upcoming", isSelected: !showPast) { showPast = false }
                    ChipView(title: "Past", isSelected: showPast) { showPast = true }
                }

                if !showPast, let next = nextBooking {
                    let days = max(0, Calendar.current.dateComponents([.day], from: Date(), to: next.date).day ?? 0)
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(days == 0 ? "Coming up today" : "Coming up in \(days) day" + (days == 1 ? "" : "s"))
                                .font(.headline)
                            Text(next.activityTitle + " · " + next.date.shortDateTimeText)
                                .font(.footnote)
                        }
                    } icon: {
                        Image(systemName: "calendar.badge.clock")
                    }
                    .foregroundStyle(.white)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.brown, in: .rect(cornerRadius: Theme.cornerRadius))
                }

                if shownBookings.isEmpty {
                    ContentUnavailableView("No bookings", systemImage: "ticket")
                }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 320), alignment: .top)], spacing: Theme.spacingM) {
                    ForEach(shownBookings) { booking in
                        bookingCard(booking)
                    }
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .navigationTitle("My Bookings")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if let id = auth.profile?.id {
                viewModel.listenToMyBookings(userId: id)
            }
        }
        .onDisappear {
            viewModel.stopListening()
        }
        .errorAlert($viewModel.errorMessage)
        .confirmationDialog("Cancel this booking?", isPresented: Binding(get: { bookingToCancel != nil }, set: { if !$0 { bookingToCancel = nil } }), titleVisibility: .visible) {
            Button("Cancel booking", role: .destructive) {
                if let booking = bookingToCancel {
                    cancel(booking)
                }
            }
            Button("Keep booking", role: .cancel) { }
        } message: {
            if let booking = bookingToCancel {
                Text(booking.activityTitle + " · " + booking.date.shortDateTimeText + ". Your seats go back to other people.")
            }
        }
    }

    func bookingCard(_ booking: Booking) -> some View {
        VStack(alignment: .leading, spacing: Theme.spacingS) {
            StatusBadge(text: booking.status == .waitlisted ? "Waitlist" : booking.status.rawValue, color: color(booking.status))
            Text(booking.activityTitle)
                .font(.headline)
                .foregroundStyle(Theme.ink)
            Text(booking.date.shortDateTimeText + " · \(booking.participants) " + (booking.participants == 1 ? "person" : "people"))
                .font(.subheadline)
                .foregroundStyle(Theme.ink2)
            Text(booking.reference)
                .font(.caption.monospaced())
                .foregroundStyle(Theme.ink2)

            if booking.status == .waitlisted {
                Text("If a spot opens you'll get a notification.")
                    .font(.footnote)
                    .foregroundStyle(Theme.ink2)
            } else if viewModel.canCancel(booking) {
                Label("Free cancellation until " + booking.date.addingTimeInterval(-86_400).shortDateTimeText, systemImage: "checkmark.shield")
                    .font(.footnote)
                    .foregroundStyle(Theme.success)
            }

            HStack(spacing: Theme.spacingS) {
                if viewModel.canCancel(booking) {
                    Button(booking.status == .waitlisted ? "Leave waitlist" : "Cancel") {
                        bookingToCancel = booking
                    }
                    .buttonStyle(.huwa(.outline, fullWidth: false))
                }
                if booking.status == .confirmed && !showPast {
                    NavigationLink("Code") {
                        BookingConfirmationView(booking: booking)
                    }
                    .buttonStyle(.huwa(.secondary, fullWidth: false))
                }
            }
        }
        .huwaCard()
        .overlay(RoundedRectangle(cornerRadius: Theme.cornerRadius).stroke(Theme.line))
    }

    func color(_ status: BookingStatus) -> Color {
        switch status {
        case .confirmed, .completed: return Theme.success
        case .pending, .waitlisted: return Theme.warning
        case .cancelled: return Theme.error
        }
    }

    func cancel(_ booking: Booking) {
        Task {
            do {
                try await viewModel.cancel(booking)
            } catch {
                viewModel.errorMessage = error.localizedDescription
            }
        }
    }
}

#Preview {
    NavigationStack {
        MyBookingsView(viewModel: .preview)
    }
    .environment(AuthViewModel.preview(0))
}
