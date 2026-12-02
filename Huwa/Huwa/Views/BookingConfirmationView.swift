//
//  BookingConfirmationView.swift
//  Huwa
//
//  Figma: Booking-Confirmed
//

import SwiftUI
import CoreImage.CIFilterBuiltins

struct BookingConfirmationView: View {
    let booking: Booking
    /// "Back to Discover". Hidden when nil.
    var onDone: (() -> Void)?
    @Environment(AuthViewModel.self) private var auth
    @State var viewModel = BookingViewModel()
    @State private var activity: Activity?

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.spacingM) {
                header
                detailsCard
                checkInCard

                NavigationLink {
                    ContentUnavailableView("Coming soon", systemImage: "hammer")   // Task 2: MyBookingsView()
                } label: {
                    Text("View my bookings")
                }
                .buttonStyle(.huwa(.primary))

                if let onDone {
                    Button("Back to Discover", action: onDone)
                        .buttonStyle(.huwa(.secondary))
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .navigationBarBackButtonHidden()
        .task {
            activity = await viewModel.activity(id: booking.activityId)
        }
    }

    // MARK: Parts of the screen

    var header: some View {
        VStack(spacing: Theme.spacingS) {
            Image(systemName: "checkmark")
                .font(.system(size: 30, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 64, height: 64)
                .background(Theme.success, in: .circle)
                .padding(16)
                .background(Theme.successBackground, in: .circle)
            Text("You're booked!")
                .font(.largeTitle.bold())
                .foregroundStyle(Theme.ink)
            if let email = auth.profile?.email {
                Text("A confirmation was sent to " + email)
                    .font(.subheadline)
                    .foregroundStyle(Theme.ink2)
            }
            StatusBadge(text: "Booking ref · " + booking.reference, color: .white, background: Theme.brown)
        }
        .padding(.top, Theme.spacingL)
    }

    var detailsCard: some View {
        VStack(alignment: .leading, spacing: Theme.spacingM) {
            HStack(spacing: Theme.spacingM) {
                RemoteImage(urlString: activity?.imageURL, symbol: activity?.symbol ?? "sparkles", height: 56)
                    .frame(width: 56, height: 56)
                    .clipShape(.rect(cornerRadius: Theme.smallCornerRadius))
                VStack(alignment: .leading, spacing: 4) {
                    Text(booking.activityTitle)
                        .font(.headline)
                        .foregroundStyle(Theme.ink)
                    StatusBadge(text: "✓ " + booking.status.rawValue, color: Theme.success, background: Theme.successBackground)
                }
            }
            Divider()
            row("calendar", "Date & time", booking.date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).year().hour().minute()))
            if let activity {
                row("mappin.and.ellipse", "Location", activity.address + ", " + activity.area)
            }
            row("person.2", "Participants", "\(booking.participants) " + (booking.participants == 1 ? "person" : "people"))
            row("ticket", booking.paymentMethod == .payAtVenue ? "To pay" : "Paid", booking.totalPrice.bhdText + " · " + booking.paymentMethod.rawValue)
        }
        .huwaCard()
    }

    func row(_ icon: String, _ title: String, _ value: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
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

    var checkInCard: some View {
        HStack(spacing: Theme.spacingM) {
            qrCode(booking.reference)
                .interpolation(.none)
                .resizable()
                .frame(width: 76, height: 76)
            VStack(alignment: .leading, spacing: 4) {
                Text("Check-in code")
                    .font(.headline)
                    .foregroundStyle(Theme.ink)
                Text("Show this to the provider when you arrive.")
                    .font(.caption)
                    .foregroundStyle(Theme.ink2)
            }
        }
        .huwaCard()
    }

    /// Makes a QR code picture from the booking reference.
    func qrCode(_ text: String) -> Image {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(text.utf8)
        if let output = filter.outputImage,
           let picture = CIContext().createCGImage(output, from: output.extent) {
            return Image(decorative: picture, scale: 1)
        }
        return Image(systemName: "qrcode")
    }
}

#Preview("Booking confirmed") {
    NavigationStack {
        BookingConfirmationView(booking: SampleData.abbasPottery, onDone: {}, viewModel: .preview)
    }
    .environment(AuthViewModel.preview(0))
}
