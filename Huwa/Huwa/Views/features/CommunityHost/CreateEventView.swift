//
//  CreateEventView.swift
//

import SwiftUI
import MapKit

struct CreateEventView: View {
    var event: CommunityEvent? = nil
    @State var viewModel = EventsViewModel()
    @Environment(AuthViewModel.self) private var auth
    @State private var title = ""
    @State private var details = ""
    @State private var category = Category.all[0].name
    @State private var date = Date().addingTimeInterval(86_400)
    @State private var showDatePicker = false
    @State private var area = BahrainArea.all[0]
    @State private var locationName = ""
    @State private var pinLatitude: Double?          // the exact place picked on the map
    @State private var pinLongitude: Double?
    @State private var showLocationPicker = false
    @State private var capacity = 20
    @State private var ticketPrice = 0.0
    @State private var whatToBring = ""
    @State private var errorMessage: String?
    @State private var showDone = false
    @State private var imageURL: String?

    @State private var isTicketed = false
    @State private var priceText = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                PhotoUploadButton(imageURL: $imageURL, title: "Add a cover photo")

                HuwaTextField(title: "Event title", text: $title, prompt: "e.g. Sunset Beach Clean-up")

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
                        label("Capacity")
                        HStack(spacing: 6) {
                            Button {
                                capacity -= 1
                            } label: {
                                Image(systemName: "minus")
                                    .font(.footnote.weight(.semibold))
                                    .frame(width: 30, height: 30)
                                    .background(Theme.sand, in: .circle)
                            }
                            .disabled(capacity <= 2)
                            .accessibilityLabel("Fewer people")

                            Text("\(capacity) people")
                                .font(.subheadline)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                                .frame(maxWidth: .infinity)

                            Button {
                                capacity += 1
                            } label: {
                                Image(systemName: "plus")
                                    .font(.footnote.weight(.semibold))
                                    .frame(width: 30, height: 30)
                                    .background(Theme.sand, in: .circle)
                            }
                            .disabled(capacity >= 500)
                            .accessibilityLabel("More people")
                        }
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, 10)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(Theme.card, in: .rect(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.line))
                    }
                }

                label("Description")
                TextField("What will happen? Who is it for?", text: $details, axis: .vertical)
                    .lineLimit(3...6)
                    .padding(14)
                    .background(Theme.card, in: .rect(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.line))

                label("Date and start time")
                Button {
                    showDatePicker = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "calendar")
                            .foregroundStyle(Theme.ink2)
                        Text(date.formatted(date: .abbreviated, time: .shortened))
                            .foregroundStyle(Theme.ink)
                        Spacer()
                    }
                    .padding(.horizontal, 12)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(Theme.card, in: .rect(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.line))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Date and start time, " + date.formatted(date: .long, time: .shortened))
                .sheet(isPresented: $showDatePicker) {
                    DatePicker("Date and start time", selection: $date, in: Date()...)
                        .datePickerStyle(.graphical)
                        .tint(Theme.brown)
                        .padding()
                        .presentationDetents([.large])
                }

                HStack(spacing: Theme.spacingS) {
                    VStack(alignment: .leading, spacing: 6) {
                        label("Area")
                        Picker("Area", selection: $area) {
                            ForEach(BahrainArea.all) { Text($0.name).tag($0) }
                        }
                        .pickerStyle(.menu)
                        .tint(Theme.ink)
                        .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
                        .background(Theme.card, in: .rect(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.line))
                    }
                    HuwaTextField(title: "Location", text: $locationName, prompt: "Meeting point", systemImage: "mappin")
                }

                label("Exact location")
                PinnedLocationField(latitude: pinLatitude, longitude: pinLongitude) {
                    showLocationPicker = true
                }
                .sheet(isPresented: $showLocationPicker) {
                    LocationPickerView(start: CLLocationCoordinate2D(latitude: pinLatitude ?? area.latitude, longitude: pinLongitude ?? area.longitude)) { coordinate, name in
                        pinLatitude = coordinate.latitude
                        pinLongitude = coordinate.longitude
                        area = BahrainArea.nearest(to: coordinate)
                        if locationName.isEmpty, let name {
                            locationName = name
                        }
                    }
                }

                label("Price")
                HStack(spacing: Theme.spacingS) {
                    ChipView(title: "Free RSVP", isSelected: !isTicketed) { isTicketed = false }
                    ChipView(title: "Ticketed", isSelected: isTicketed) { isTicketed = true }
                }
                if isTicketed {
                    HuwaTextField(title: "Ticket price (BHD)", text: $priceText, prompt: "e.g. 3")
                        .keyboardType(.decimalPad)
                }

                HuwaTextField(title: "What should people bring?", text: $whatToBring, prompt: "Water bottle, hat, closed shoes", helperText: "Separate with commas")
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .safeAreaInset(edge: .bottom) {
            Button(event == nil ? "Submit for review" : "Save changes") { save() }
                .buttonStyle(.huwa(.primary))
                .padding()
                .background(Theme.card)
        }
        .navigationTitle(event == nil ? "New event" : "Edit event")
        .navigationBarTitleDisplayMode(.inline)
        .errorAlert($errorMessage)
        .alert("Event submitted", isPresented: $showDone) {
            Button("OK") {}
        } message: {
            Text("An admin will review it. We'll notify you when it's live.")
        }
        .onAppear(perform: fill)
    }

    func label(_ text: String) -> some View {
        Text(text)
            .font(.subheadline.weight(.medium))
            .foregroundStyle(Theme.ink2)
    }

    func fill() {
        guard let event else { return }
        title = event.title
        details = event.details
        category = event.category
        date = event.date
        locationName = event.locationName
        pinLatitude = event.latitude
        pinLongitude = event.longitude
        area = BahrainArea.nearest(to: CLLocationCoordinate2D(latitude: event.latitude, longitude: event.longitude))
        capacity = event.capacity
        ticketPrice = event.ticketPrice
        whatToBring = event.whatToBring.joined(separator: ", ")
        imageURL = event.imageURL
        isTicketed = event.ticketPrice > 0
        priceText = event.ticketPrice > 0 ? String(event.ticketPrice) : ""
    }

    func save() {
        guard let user = auth.profile else { return }
        ticketPrice = isTicketed ? (Double(priceText) ?? -1) : 0
        if title.count < 3 || details.count < 10 || locationName.isEmpty || ticketPrice < 0 {
            errorMessage = "Fill in the title, a description (10+ characters), the meeting point and a valid price."
            return
        }
        var item = event ?? CommunityEvent(title: "", details: "", category: "", symbol: "", hostId: user.id, hostName: user.businessName ?? user.firstName, date: Date(), locationName: "", latitude: 0, longitude: 0, capacity: 0, ticketPrice: 0, attendeeIds: [], whatToBring: [], imageURL: nil, hostUpdate: nil, status: .pending)
        item.title = title
        item.details = details
        item.category = category
        item.symbol = Category.all.first { $0.name == category }?.symbol ?? "star"
        item.date = date
        item.locationName = locationName
        item.latitude = pinLatitude ?? area.latitude       // the exact pin, or the middle of the area
        item.longitude = pinLongitude ?? area.longitude
        item.capacity = max(capacity, item.attendeeIds.count)
        item.ticketPrice = ticketPrice
        item.whatToBring = whatToBring.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        item.imageURL = imageURL
        item.status = .pending

        let isNew = event == nil
        Task {
            do {
                try await viewModel.save(item, isNew: isNew)
                showDone = true
            } catch {
                errorMessage = error.localizedDescription
            }
        }
        if isNew {
            title = ""
            details = ""
            locationName = ""
            pinLatitude = nil
            pinLongitude = nil
            whatToBring = ""
            imageURL = nil
        }
    }
}

#Preview {
    NavigationStack {
        CreateEventView(viewModel: .preview)
    }
    .environment(AuthViewModel.preview(2))
}
