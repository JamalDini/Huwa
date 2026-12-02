//
//  BookingView.swift
//

import SwiftUI

struct BookingView: View {
    let activity: Activity
    @Environment(AuthViewModel.self) private var auth
    @Environment(\.dismiss) private var dismiss
    @State var viewModel = BookingViewModel()
    @State private var selectedDay: Date?
    @State private var selectedSession: ActivitySession?
    @State private var participants = 1
    @State private var payment = PaymentMethod.card
    @State private var confirmedBooking: Booking?
    @State private var waitlistedBooking: Booking?
    @State private var errorMessage: String?

    /// The payment options shown in Figma.
    let paymentOptions: [PaymentMethod] = [.card, .benefitPay, .payAtVenue]

    /// The chosen time has no seats left.
    var isFull: Bool {
        guard let session = selectedSession else { return false }
        return viewModel.spotsLeft(session) == 0
    }

    var peopleText: String {
        "\(participants) " + (participants == 1 ? "person" : "people")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                if let booking = waitlistedBooking {
                    waitlistBanner(booking)
                }
                activityHeader

                title("Choose a date")
                dateStrip

                title("Choose a time")
                if viewModel.upcomingSessions.isEmpty {
                    Text("No sessions yet. Check again later.")
                        .foregroundStyle(Theme.ink2)
                }
                ForEach(viewModel.sessions(on: selectedDay)) { session in
                    sessionRow(session)
                }

                if isFull {
                    fullMessage
                }
                participantsCard
                summaryCard

                if activity.price > 0 {
                    title("Payment")
                    paymentPicker
                }

                Label("Free cancellation until 24 h before the session.", systemImage: "checkmark.shield")
                    .font(.footnote)
                    .foregroundStyle(Theme.ink2)
                    .huwaCard()
            }
            .padding()
        }
        .huwaScreenBackground()
        .safeAreaInset(edge: .bottom) {
            bottomBar
        }
        .navigationTitle("Book activity")
        .navigationBarTitleDisplayMode(.inline)
        .errorAlert($errorMessage)
        .onAppear {
            viewModel.listenToSessions(activityId: activity.id)
            if let id = auth.profile?.id {
                viewModel.listenToMyBookings(userId: id)
            }
            selectedDay = viewModel.days.first        // previews already have sessions
        }
        .onDisappear {
            viewModel.stopListening()
        }
        .onChange(of: viewModel.sessions) {
            // Firestore sends the sessions a moment later: pick the first day
            if selectedDay == nil {
                selectedDay = viewModel.days.first
            }
        }
        .navigationDestination(item: $confirmedBooking) { booking in
            BookingConfirmationView(booking: booking) {
                confirmedBooking = nil
                dismiss()          // "Back to Discover": closes the booking screen too
            }
        }
    }

    // MARK: Parts of the screen

    func title(_ text: String) -> some View {
        Text(text)
            .font(.title3.bold())
            .foregroundStyle(Theme.ink)
    }

    var activityHeader: some View {
        HStack(spacing: Theme.spacingM) {
            RemoteImage(urlString: activity.imageURL, symbol: activity.symbol, height: 58)
                .frame(width: 58, height: 58)
                .clipShape(.rect(cornerRadius: Theme.smallCornerRadius))
            VStack(alignment: .leading, spacing: 2) {
                Text(activity.title)
                    .font(.headline)
                    .foregroundStyle(Theme.ink)
                Text(activity.providerName + " · " + activity.area)
                    .font(.footnote)
                    .foregroundStyle(Theme.ink2)
            }
        }
        .huwaCard(padding: 12)
    }

    /// One card for each day that has sessions.
    var dateStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(viewModel.days, id: \.self) { day in
                    let left = viewModel.spotsLeft(on: day)
                    let isSelected = day == selectedDay
                    Button {
                        selectedDay = day
                        selectedSession = nil
                    } label: {
                        VStack(spacing: 2) {
                            Text(day.formatted(.dateTime.weekday(.abbreviated)))
                                .font(.subheadline)
                            Text(day.formatted(.dateTime.day()))
                                .font(.title2.bold())
                            Text(left == 0 ? "Full" : "\(left) left")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(isSelected ? .white : (left == 0 ? Theme.error : Theme.success))
                        }
                        .foregroundStyle(isSelected ? .white : Theme.ink)
                        .frame(width: 62, height: 84)
                        .background(isSelected ? Theme.brown : Theme.card, in: .rect(cornerRadius: Theme.cornerRadius))
                        .overlay {
                            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                                .stroke(Theme.line)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    func sessionRow(_ session: ActivitySession) -> some View {
        let left = viewModel.spotsLeft(session)
        let isSelected = selectedSession?.id == session.id
        let end = session.date.addingTimeInterval(Double(activity.durationMinutes) * 60)
        let time = session.date.formatted(date: .omitted, time: .shortened) + " – " + end.formatted(date: .omitted, time: .shortened)
        let border = isSelected ? (left == 0 ? Theme.error : Theme.brown) : Theme.line

        return Button {
            selectedSession = session
            waitlistedBooking = nil
        } label: {
            HStack(spacing: 12) {
                Image(systemName: isSelected ? "smallcircle.filled.circle" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? border : Theme.ink2)
                VStack(alignment: .leading, spacing: 2) {
                    Text(time)
                        .font(.headline)
                        .foregroundStyle(left == 0 && !isSelected ? Theme.ink2 : Theme.ink)
                    Text(left == 0 ? "Full · \(session.bookedCount)/\(session.capacity) booked" : "\(left) spots left")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(left == 0 ? Theme.error : (left <= 2 ? Theme.warning : Theme.success))
                }
                Spacer()
                Text(activity.price == 0 ? "Free" : "BHD " + activity.price.formatted())
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.ink2)
            }
            .huwaCard()
            .overlay {
                RoundedRectangle(cornerRadius: Theme.cornerRadius)
                    .stroke(border, lineWidth: isSelected ? 2 : 1)
            }
        }
        .buttonStyle(.plain)
    }

    var fullMessage: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.circle")
            VStack(alignment: .leading, spacing: 4) {
                Text("This session is full")
                    .font(.headline)
                Text("Join the waitlist and we'll notify you if a spot opens.")
                    .font(.subheadline)
                    .foregroundStyle(Theme.ink)
            }
        }
        .foregroundStyle(Theme.error)
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.errorBackground, in: .rect(cornerRadius: Theme.cornerRadius))
    }

    var participantsCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Participants")
                    .font(.headline)
                    .foregroundStyle(Theme.ink)
                Text("Up to \(BookingViewModel.maxParticipants) per booking")
                    .font(.caption)
                    .foregroundStyle(Theme.ink2)
            }
            Spacer()
            Button {
                participants -= 1
            } label: {
                Image(systemName: "minus")
                    .frame(width: Theme.minTapSize, height: Theme.minTapSize)
                    .background(Theme.sand, in: .circle)
                    .foregroundStyle(Theme.brown)
            }
            .disabled(participants == 1)
            .accessibilityLabel("Fewer people")
            Text("\(participants)")
                .font(.title3.bold())
                .frame(minWidth: 28)
            Button {
                participants += 1
            } label: {
                Image(systemName: "plus")
                    .frame(width: Theme.minTapSize, height: Theme.minTapSize)
                    .background(Theme.brown, in: .circle)
                    .foregroundStyle(.white)
            }
            .disabled(participants == BookingViewModel.maxParticipants)
            .accessibilityLabel("More people")
        }
        .buttonStyle(.plain)
        .huwaCard()
    }

    var summaryCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Booking summary")
                .font(.headline)
            LabeledContent(activity.price.bhdText + " × " + peopleText,
                           value: (activity.price * Double(participants)).bhdText)
            if activity.price > 0 {
                LabeledContent("Booking fee", value: BookingViewModel.bookingFee.bhdText)
            }
            Divider()
            LabeledContent("Total", value: isFull ? "—" : viewModel.total(activity: activity, participants: participants).bhdText)
                .font(.headline)
        }
        .font(.subheadline)
        .foregroundStyle(Theme.ink)
        .huwaCard()
    }

    var paymentPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Theme.spacingS) {
                ForEach(paymentOptions, id: \.self) { method in
                    ChipView(title: method.rawValue, isSelected: payment == method) {
                        payment = method
                    }
                }
            }
        }
    }

    var bottomBar: some View {
        HStack {
            if isFull {
                Button("Join waitlist", systemImage: "clock") {
                    confirm()
                }
                .buttonStyle(.huwa(.primary))
            } else {
                VStack(alignment: .leading, spacing: 2) {
                    Text(viewModel.total(activity: activity, participants: participants).bhdText)
                        .font(.title3.bold())
                        .foregroundStyle(Theme.ink)
                    Text(peopleText + (selectedDay.map { " · " + $0.formatted(.dateTime.weekday(.abbreviated).day()) } ?? ""))
                        .font(.caption)
                        .foregroundStyle(Theme.ink2)
                }
                Spacer()
                Button("Confirm booking") {
                    confirm()
                }
                .buttonStyle(.huwa(.primary))
                .frame(width: 210)
            }
        }
        .padding()
        .background(Theme.card)
        .overlay(alignment: .top) {
            Divider()
        }
    }

    func waitlistBanner(_ booking: Booking) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "clock")
                .foregroundStyle(.white)
                .frame(width: 32, height: 32)
                .background(Theme.caramel, in: .circle)
            Text("You're on the waitlist for " + booking.date.formatted(date: .omitted, time: .shortened) + ". We'll notify you if a spot opens.")
                .font(.subheadline)
                .foregroundStyle(.white)
            Spacer()
            NavigationLink("View") {
                ContentUnavailableView("Coming soon", systemImage: "hammer")   // Task 2: MyBookingsView()
            }
            .font(.subheadline.bold())
            .foregroundStyle(Theme.caramel)
        }
        .padding()
        .background(Theme.brownDark, in: .rect(cornerRadius: Theme.cornerRadius))
    }

    // MARK: Actions

    func confirm() {
        guard let session = selectedSession else {
            errorMessage = "Choose a time first."
            return
        }
        if viewModel.hasBooked(session) {
            errorMessage = "You already booked this session."
            return
        }
        guard let user = auth.profile else { return }
        do {
            let booking = try viewModel.book(activity: activity, session: session, participants: participants, payment: payment, user: user)
            if booking.status == .waitlisted {
                waitlistedBooking = booking      // Figma: the banner shows on this screen
            } else {
                confirmedBooking = booking
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview("Booking") {
    NavigationStack {
        BookingView(activity: SampleData.pottery, viewModel: .preview)
    }
    .environment(AuthViewModel.preview(0))
}
