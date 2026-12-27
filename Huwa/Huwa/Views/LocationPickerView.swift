//
//  LocationPickerView.swift
//

import SwiftUI
import MapKit

struct LocationPickerView: View {
    let start: CLLocationCoordinate2D
    var onDone: (CLLocationCoordinate2D, String?) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var pin: CLLocationCoordinate2D?
    @State private var placeName: String?
    @State private var position: MapCameraPosition = .automatic
    @State private var searchText = ""
    @State private var results: [MKMapItem] = []
    @State private var locationManager = LocationManager()
    @State private var waitingForMyLocation = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 8) {
                    SearchBar(text: $searchText, prompt: "Search a place, e.g. Karbabad Beach")

                    ForEach(results.prefix(4), id: \.self) { item in
                        Button {
                            choose(item)
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.name ?? "Place")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(Theme.ink)
                                Text(item.address?.shortAddress ?? item.address?.fullAddress ?? "")
                                    .font(.caption)
                                    .foregroundStyle(Theme.ink2)
                                    .lineLimit(1)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()

                MapReader { proxy in
                    Map(position: $position) {
                        UserAnnotation()
                        if let pin {
                            Marker(placeName ?? "Here", systemImage: "mappin", coordinate: pin)
                                .tint(Theme.brown)
                        }
                    }
                    .onTapGesture { point in
                        if let coordinate = proxy.convert(point, from: .local) {
                            pin = coordinate
                            placeName = nil
                        }
                    }
                }
                .overlay(alignment: .topTrailing) {
                    Button {
                        waitingForMyLocation = true
                        locationManager.request()
                    } label: {
                        Image(systemName: "location.fill")
                            .frame(width: 44, height: 44)
                            .background(Theme.card, in: .circle)
                    }
                    .accessibilityLabel("Use my location")
                    .padding()
                }
            }
            .huwaScreenBackground()
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 8) {
                    Text("Search for the place or tap the map to put the pin exactly there.")
                        .font(.caption)
                        .foregroundStyle(Theme.ink2)
                        .multilineTextAlignment(.center)
                    Button("Use this place") {
                        if let pin {
                            onDone(pin, placeName)
                        }
                        dismiss()
                    }
                    .buttonStyle(.huwa(.primary))
                    .disabled(pin == nil)
                }
                .padding()
                .background(Theme.card)
            }
            .navigationTitle("Exact location")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onAppear {
                pin = start
                moveCamera(to: start)
            }
            .task(id: searchText) {
                try? await Task.sleep(for: .milliseconds(400))
                await search()
            }
            .onChange(of: locationManager.location) {
                if waitingForMyLocation, let location = locationManager.location {
                    pin = location.coordinate
                    placeName = nil
                    moveCamera(to: location.coordinate)
                    waitingForMyLocation = false
                }
            }
        }
    }

    func search() async {
        guard searchText.count >= 2 else {
            results = []
            return
        }
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = searchText
        request.region = MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: 26.07, longitude: 50.55),
                                            latitudinalMeters: 60_000, longitudinalMeters: 60_000)
        let response = try? await MKLocalSearch(request: request).start()
        results = response?.mapItems ?? []
    }

    func choose(_ item: MKMapItem) {
        let coordinate = item.location.coordinate
        pin = coordinate
        placeName = item.name
        results = []
        moveCamera(to: coordinate)
    }

    func moveCamera(to coordinate: CLLocationCoordinate2D) {
        position = .region(MKCoordinateRegion(center: coordinate, latitudinalMeters: 1_200, longitudinalMeters: 1_200))
    }
}

struct PinnedLocationField: View {
    let latitude: Double?
    let longitude: Double?
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                if let latitude, let longitude {
                    let coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
                    Map(position: .constant(.region(MKCoordinateRegion(center: coordinate, latitudinalMeters: 800, longitudinalMeters: 800)))) {
                        Marker("", systemImage: "mappin", coordinate: coordinate)
                            .tint(Theme.brown)
                    }
                    .frame(height: 140)
                    .allowsHitTesting(false)
                }
                Label(latitude == nil ? "Pin the exact place on the map" : "Change the pin", systemImage: "mappin.and.ellipse")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.brown)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(Theme.card)
            .clipShape(.rect(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.line))
        }
        .buttonStyle(.plain)
    }
}

extension BahrainArea {
    static func nearest(to coordinate: CLLocationCoordinate2D) -> BahrainArea {
        let point = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        return all.min {
            point.distance(from: CLLocation(latitude: $0.latitude, longitude: $0.longitude)) <
            point.distance(from: CLLocation(latitude: $1.latitude, longitude: $1.longitude))
        } ?? all[0]
    }
}

#Preview {
    LocationPickerView(start: CLLocationCoordinate2D(latitude: 26.2235, longitude: 50.5876)) { _, _ in }
}
