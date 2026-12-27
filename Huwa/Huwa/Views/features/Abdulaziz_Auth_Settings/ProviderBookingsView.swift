
import SwiftUI

struct ProviderBookingsView: View {
    @Environment(AuthViewModel.self) private var auth
    @State var viewModel = ProviderViewModel()
    @State private var showPast = false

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
        .navigationTitle("Bookings")
        .onAppear {
            if let id = auth.profile?.id {
                viewModel.startListening(providerId: id)
            }
        }
        .errorAlert($viewModel.errorMessage)
    }

    func bookingCard(_ booking: Booking) -> some View {
        VStack(alignment: .leading, spacing: Theme.spacingS) {
            Text(booking.date.shortDateTimeText + " · " + booking.activityTitle)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.caramel)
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
                if booking.status == .confirmed && booking.date < Date() {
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
