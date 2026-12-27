//
//  ActivityFormView.swift
//

import SwiftUI
import MapKit

struct ActivityFormView: View {
    let activity: Activity?
    var viewModel: ProviderViewModel
    @Environment(AuthViewModel.self) private var auth
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var summary = ""
    @State private var category = Category.all[0].name
    @State private var difficulty = Difficulty.beginner
    @State private var price = 0.0
    @State private var duration = 60
    @State private var capacity = 8
    @State private var minimumAge = 0
    @State private var area = BahrainArea.all[0]
    @State private var address = ""
    @State private var pinLatitude: Double?          // the exact place picked on the map
    @State private var pinLongitude: Double?
    @State private var showLocationPicker = false
    @State private var included = ""
    @State private var newSessionDate = Date().addingTimeInterval(86_400)
    @State private var showDatePicker = false
    @State private var imageURL: String?
    @State private var errorMessage: String?

    @State private var priceText = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                label("Photos")
                PhotoUploadButton(imageURL: $imageURL, title: "Add a cover photo")

                HuwaTextField(title: "Title", text: $title, prompt: "e.g. Beginner Pottery Workshop")

                HStack(spacing: Theme.spacingS) {
                    menuField("Category") {
                        Picker("Category", selection: $category) {
                            ForEach(Category.all) { Text($0.name).tag($0.name) }
                        }
                    }
                    menuField("Difficulty") {
                        Picker("Difficulty", selection: $difficulty) {
                            ForEach(Difficulty.allCases, id: \.self) { Text($0.rawValue) }
                        }
                    }
                }

                label("Description")
                TextField("What will people do? What should they expect?", text: $summary, axis: .vertical)
                    .lineLimit(3...6)
                    .padding(14)
                    .background(Theme.card, in: .rect(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.line))

                HStack(spacing: Theme.spacingS) {
                    menuField("Area") {
                        Picker("Area", selection: $area) {
                            ForEach(BahrainArea.all) { Text($0.name).tag($0) }
                        }
                    }
                    HuwaTextField(title: "Location", text: $address, prompt: "Road, block", systemImage: "mappin")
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
                        if address.isEmpty, let name {
                            address = name
                        }
                    }
                }

                HStack(spacing: Theme.spacingS) {
                    HuwaTextField(title: "Price per person (BHD)", text: $priceText, prompt: "0 = free")
                        .keyboardType(.decimalPad)
                    stepperField("Capacity / session", "\(capacity) people", value: $capacity, range: 1...100, step: 1)
                }
                HStack(spacing: Theme.spacingS) {
                    stepperField("Duration", duration.durationText, value: $duration, range: 30...480, step: 30)
                    stepperField("Minimum age", minimumAge == 0 ? "All ages" : "\(minimumAge)+", value: $minimumAge, range: 0...21, step: 1)
                }

                HuwaTextField(title: "What's included", text: $included, prompt: "Clay, Tools, Apron", helperText: "Separate with commas")

                if let activity {
                    label("Sessions")
                    ForEach(viewModel.sessions) { session in
                        HStack {
                            Image(systemName: "calendar")
                                .foregroundStyle(Theme.brown)
                            Text(session.date.shortDateTimeText)
                            Spacer()
                            Text("\(session.bookedCount)/\(session.capacity)")
                                .foregroundStyle(Theme.ink2)
                        }
                        .font(.subheadline)
                        .huwaCard(padding: 12)
                    }
                    label("New session")
                    Button {
                        showDatePicker = true
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "calendar")
                                .foregroundStyle(Theme.ink2)
                            Text(newSessionDate.formatted(date: .abbreviated, time: .shortened))
                                .foregroundStyle(Theme.ink)
                            Spacer()
                        }
                        .padding(.horizontal, 12)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(Theme.card, in: .rect(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.line))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("New session, " + newSessionDate.formatted(date: .long, time: .shortened))
                    .sheet(isPresented: $showDatePicker) {
                        DatePicker("New session", selection: $newSessionDate, in: Date()...)
                            .datePickerStyle(.graphical)
                            .tint(Theme.brown)
                            .padding()
                            .presentationDetents([.large])
                    }
                    Button("Add session", systemImage: "plus") {
                        do {
                            try viewModel.addSession(activityId: activity.id, date: newSessionDate, capacity: capacity)
                        } catch {
                            errorMessage = error.localizedDescription
                        }
                    }
                    .buttonStyle(.huwa(.outline))
                } else {
                    Text("You can add sessions after the listing is saved.")
                        .font(.footnote)
                        .foregroundStyle(Theme.ink2)
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .safeAreaInset(edge: .bottom) {
            Button("Submit for approval") {
                save()
            }
            .buttonStyle(.huwa(.primary))
            .padding()
            .background(Theme.card)
        }
        .navigationTitle(activity == nil ? "New listing" : "Edit listing")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
        }
        .errorAlert($errorMessage)
        .onAppear {
            fill()
            if let activity {
                viewModel.listenToSessions(activityId: activity.id)
            }
        }
    }

    func label(_ text: String) -> some View {
        Text(text)
            .font(.subheadline.weight(.medium))
            .foregroundStyle(Theme.ink2)
    }

    func menuField<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            label(title)
            content()
                .pickerStyle(.menu)
                .tint(Theme.ink)
                .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
                .background(Theme.card, in: .rect(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.line))
        }
    }

    func stepperField(_ title: String, _ value: String, value binding: Binding<Int>, range: ClosedRange<Int>, step: Int) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            label(title)
            Stepper(value, value: binding, in: range, step: step)
                .font(.subheadline)
                .padding(.horizontal, 12)
                .frame(minHeight: 50)
                .background(Theme.card, in: .rect(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.line))
        }
    }

    func fill() {
        guard let activity else { return }
        title = activity.title
        summary = activity.summary
        category = activity.category
        difficulty = activity.difficulty
        price = activity.price
        duration = activity.durationMinutes
        capacity = activity.capacity
        minimumAge = activity.minimumAge
        address = activity.address
        included = activity.included.joined(separator: ", ")
        area = BahrainArea.all.first { $0.name == activity.area } ?? BahrainArea.all[0]
        pinLatitude = activity.latitude
        pinLongitude = activity.longitude
        imageURL = activity.imageURL
        priceText = activity.price == 0 ? "" : String(activity.price)
    }

    func save() {
        guard let user = auth.profile else { return }
        price = Double(priceText) ?? (priceText.isEmpty ? 0 : -1)
        if title.count < 3 || summary.count < 10 || address.isEmpty || price < 0 {
            errorMessage = "Fill in the title, a description (10+ characters), the address and a valid price."
            return
        }
        let symbol = Category.all.first { $0.name == category }?.symbol ?? "star"
        let items = included.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }

        var item = activity ?? Activity(title: "", summary: "", category: "", symbol: "", difficulty: .beginner, providerId: user.id, providerName: user.businessName ?? user.firstName, price: 0, durationMinutes: 0, capacity: 0, minimumAge: 0, area: "", address: "", latitude: 0, longitude: 0, imageURL: nil, included: [], rating: 0, reviewCount: 0, status: .pending, adminNote: nil)
        item.title = title
        item.summary = summary
        item.category = category
        item.symbol = symbol
        item.difficulty = difficulty
        item.price = price
        item.durationMinutes = duration
        item.capacity = capacity
        item.minimumAge = minimumAge
        item.area = area.name
        item.address = address
        item.latitude = pinLatitude ?? area.latitude      
        item.longitude = pinLongitude ?? area.longitude
        item.included = items
        item.imageURL = imageURL
        item.status = .pending      // every new or edited listing goes back to the admin
        item.adminNote = nil

        Task {
            do {
                try await viewModel.save(item)
                dismiss()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}

#Preview {
    NavigationStack {
        ActivityFormView(activity: SampleData.pottery, viewModel: .preview)
    }
    .environment(AuthViewModel.preview(3))
}
