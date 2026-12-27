//
//  AddExperienceView.swift
//

import SwiftUI

struct AddExperienceView: View {
    @Environment(AuthViewModel.self) private var auth
    var viewModel: HobbyLogViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var isFromBooking = false
    @State private var fromBooking: Booking?
    @State private var title = ""
    @State private var category = Category.all[0].name
    @State private var date = Date()
    @State private var showDatePicker = false
    @State private var duration = 60
    @State private var location = ""
    @State private var notes = ""
    @State private var rating = 0
    @State private var isPublic = false
    @State private var photoURL: String?
    @State private var errorMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                HStack(spacing: Theme.spacingS) {
                    ChipView(title: "Personal entry", isSelected: !isFromBooking) {
                        isFromBooking = false
                        fromBooking = nil
                    }
                    ChipView(title: "From a booking", isSelected: isFromBooking) {
                        isFromBooking = true
                    }
                }

                Label(isFromBooking ? "Attended bookings give +100 pts and count for badges." : "Personal entries are just for you. They don't give points.", systemImage: "info.circle")
                    .font(.footnote)
                    .foregroundStyle(Theme.ink2)

                if isFromBooking {
                    if viewModel.bookingsToLog.isEmpty {
                        Text("No attended bookings to log yet.")
                            .foregroundStyle(Theme.ink2)
                    }
                    ForEach(viewModel.bookingsToLog) { booking in
                        Button {
                            pick(booking)
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(booking.activityTitle)
                                        .font(.headline)
                                    Text(booking.date.shortDateText + " · +100 pts")
                                        .font(.caption)
                                        .foregroundStyle(Theme.ink2)
                                }
                                Spacer()
                                Image(systemName: fromBooking?.id == booking.id ? "smallcircle.filled.circle" : "circle")
                                    .foregroundStyle(Theme.brown)
                            }
                            .huwaCard(padding: 12)
                        }
                        .buttonStyle(.plain)
                    }
                }

                HStack(spacing: Theme.spacingS) {
                    VStack(alignment: .leading, spacing: 6) {
                        label("Category")
                        Picker("Category", selection: $category) {
                            ForEach(Category.all) { Text($0.name).tag($0.name) }
                        }
                        .pickerStyle(.menu)
                        .tint(Theme.ink)
                        .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
                        .background(Theme.card, in: .rect(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.line))
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        label("Date")
                        Button {
                            showDatePicker = true
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "calendar")
                                    .foregroundStyle(Theme.ink2)
                                Text(date.formatted(date: .abbreviated, time: .omitted))
                                    .foregroundStyle(Theme.ink)
                                Spacer()
                            }
                            .padding(.horizontal, 12)
                            .frame(maxWidth: .infinity, minHeight: 50)
                            .background(Theme.card, in: .rect(cornerRadius: 12))
                            .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.line))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Date, " + date.formatted(date: .long, time: .omitted))
                        .sheet(isPresented: $showDatePicker) {
                            DatePicker("Date", selection: $date, in: ...Date(), displayedComponents: .date)
                                .datePickerStyle(.graphical)
                                .tint(Theme.brown)
                                .padding()
                                .presentationDetents([.medium])
                        }
                    }
                }

                HuwaTextField(title: "What did you do?", text: $title, prompt: "e.g. Resin art class")
                VStack(alignment: .leading, spacing: 6) {
                    label("Duration")
                    Stepper(duration.durationText, value: $duration, in: 15...600, step: 15)
                        .padding(.horizontal, 14)
                        .frame(minHeight: 50)
                        .background(Theme.card, in: .rect(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.line))
                }
                HuwaTextField(title: "Location", text: $location, prompt: "Where was it?", systemImage: "mappin")

                label("Notes")
                TextField("How did it go? What did you learn?", text: $notes, axis: .vertical)
                    .lineLimit(3...6)
                    .padding(14)
                    .background(Theme.card, in: .rect(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.line))

                label("Photos (optional)")
                PhotoUploadButton(imageURL: $photoURL)

                label("Your rating (tap a star)")
                StarRating(rating: $rating)

                Toggle(isOn: $isPublic) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Show on my public profile")
                        Text("You can change this later")
                            .font(.caption)
                            .foregroundStyle(Theme.ink2)
                    }
                }
                .tint(Theme.brown)
                .huwaCard()
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .safeAreaInset(edge: .bottom) {
            Button("Save to Hobby Log") {
                save()
            }
            .buttonStyle(.huwa(.primary))
            .padding()
            .background(Theme.card)
        }
        .navigationTitle("New entry")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
        }
        .errorAlert($errorMessage)
    }

    func label(_ text: String) -> some View {
        Text(text)
            .font(.subheadline.weight(.medium))
            .foregroundStyle(Theme.ink2)
    }

    func pick(_ booking: Booking) {
        fromBooking = booking
        title = booking.activityTitle
        date = booking.date
    }

    func save() {
        guard let user = auth.profile else { return }
        if title.trimmingCharacters(in: .whitespaces).isEmpty || location.isEmpty {
            errorMessage = "Add what you did and where."
            return
        }
        let verified = fromBooking != nil
        let entry = ExperienceEntry(userId: user.id, title: title, category: category, date: date, durationMinutes: duration, locationName: location, notes: notes, rating: rating, isVerified: verified, activityId: fromBooking?.activityId, isPublic: isPublic, photoURLs: photoURL.map { [$0] } ?? [], points: verified ? 100 : 0)     // Only attended bookings give points
        do {
            try viewModel.add(entry, auth: auth)
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    NavigationStack {
        AddExperienceView(viewModel: .preview)
    }
    .environment(AuthViewModel.preview(0))
}
