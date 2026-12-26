//
//  AddSeatsView.swift
//

import SwiftUI

struct AddSeatsView: View {
    let booking: Booking
    var viewModel: BookingViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var activity: Activity?
    @State private var session: ActivitySession?
    @State private var extra = 1
    @State private var showPayment = false
    @State private var errorMessage: String?

    var maxExtra: Int {
        guard let session else { return 0 }
        return min(BookingViewModel.maxParticipants - booking.participants, viewModel.spotsLeft(session))
    }

    var price: Double {
        (activity?.price ?? 0) * Double(extra)
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                Text(booking.activityTitle)
                    .font(.headline)
                    .foregroundStyle(Theme.ink)
                Text(booking.date.shortDateTimeText + " · \(booking.participants) " + (booking.participants == 1 ? "person" : "people") + " now")
                    .font(.subheadline)
                    .foregroundStyle(Theme.ink2)

                if session != nil && maxExtra <= 0 {
                    Text("No more seats can be added to this booking.")
                        .foregroundStyle(Theme.ink2)
                } else if maxExtra > 0 {
                    HStack {
                        Text("Extra people")
                            .foregroundStyle(Theme.ink)
                        Spacer()
                        Text("\(extra)")
                            .font(.headline)
                            .foregroundStyle(Theme.ink)
                        Stepper("Extra people", value: $extra, in: 1...maxExtra)
                            .labelsHidden()
                    }
                    .huwaCard()

                    LabeledContent("To pay", value: price.bhdText)
                        .foregroundStyle(Theme.ink)
                        .huwaCard()
                }
                Spacer()
            }
            .padding()
            .huwaScreenBackground()
            .safeAreaInset(edge: .bottom) {
                Button(price == 0 ? "Add seats" : "Pay " + price.bhdText) {
                    if price == 0 {
                        save()
                    } else {
                        showPayment = true
                    }
                }
                .buttonStyle(.huwa(.primary))
                .disabled(maxExtra <= 0)
                .padding()
            }
            .navigationTitle("Add seats")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .sheet(isPresented: $showPayment) {
                PaymentView(amount: price) {
                    save()
                }
            }
            .errorAlert($errorMessage)
            .task {
                activity = await viewModel.activity(id: booking.activityId)
                session = await viewModel.session(id: booking.sessionId)
            }
        }
    }

    func save() {
        guard let activity else { return }
        Task {
            do {
                try await viewModel.addSeats(to: booking, extra: extra, price: activity.price)
                dismiss()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}

#Preview {
    AddSeatsView(booking: SampleData.bookings[0], viewModel: .preview)
        .environment(AuthViewModel.preview(0))
}
