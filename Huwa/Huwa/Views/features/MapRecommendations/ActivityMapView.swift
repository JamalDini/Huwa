//
//  ActivityMapView.swift
//  Huwa
//

import SwiftUI
import MapKit

struct ActivityMapView: View {
    @Environment(AuthViewModel.self) private var auth
    @State var viewModel = DiscoverViewModel()
    @State private var locationManager = LocationManager()
    @State private var position = MapCameraPosition.region(
        MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: 26.07, longitude: 50.55),
                           span: MKCoordinateSpan(latitudeDelta: 0.4, longitudeDelta: 0.4)))
    @State private var selectedId: String?
    @State private var searchText = ""
    @State private var category: String?
    @State private var manualArea = BahrainArea.all[0]

    var activities: [Activity] {
        viewModel.results(searchText: searchText, category: category, interests: [], filters: ActivityFilters())
    }

    var origin: CLLocation {
        locationManager.location ?? CLLocation(latitude: manualArea.latitude, longitude: manualArea.longitude)
    }

    var radius: Double {
        auth.profile?.searchRadiusKm ?? 10
    }

    var selected: Activity? {
        activities.first { $0.id == selectedId }
    }

    var body: some View {
        Map(position: $position, selection: $selectedId) {
            UserAnnotation()
            ForEach(activities) { activity in
                Marker(activity.title, systemImage: activity.symbol,
                       coordinate: CLLocationCoordinate2D(latitude: activity.latitude, longitude: activity.longitude))
                    .tint(Theme.brown)
                    .tag(activity.id)
            }
        }.mapControls { MapUserLocationButton() }
        .safeAreaInset(edge: .top) {
            VStack(spacing: Theme.spacingS) {
                SearchBar(text: $searchText)
                CategoryChipBar(selection: $category, allTitle: "All", allSymbol: "square.grid.2x2")
                if locationManager.isDenied {

                    Picker("Area", selection: $manualArea) {
                        ForEach(BahrainArea.all) { Text($0.name).tag($0) }
                    }
                    .pickerStyle(.menu)
                    .huwaCard(padding: Theme.spacingXS)
                }
            }
            .padding(.horizontal)
            .padding(.bottom, Theme.spacingS)
            .background(Theme.background.opacity(0.9))
        }
        .safeAreaInset(edge: .bottom) {
            if let selected {
                preview(selected)
            } else {
                nearbyStrip
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            viewModel.startListening()
            locationManager.request()
        }
        .errorAlert($viewModel.errorMessage)
    }

    var nearbyStrip: some View {
        let inRange = activities.filter { distanceKm(from: origin, to: $0) <= radius }
        return VStack(alignment: .leading, spacing: Theme.spacingS) {
            Text("\(inRange.count) activities within \(Int(radius)) km")
                .font(.headline)
                .foregroundStyle(Theme.ink)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Theme.spacingS) {
                    ForEach(inRange) { activity in
                        Button {
                            selectedId = activity.id
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(activity.title)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(Theme.ink)
                                    .lineLimit(1)
                                Text(String(format: "%.1f km · ★ %.1f", distanceKm(from: origin, to: activity), activity.rating))
                                    .font(.caption)
                                    .foregroundStyle(Theme.ink2)
                            }
                            .frame(width: 180, alignment: .leading)
                            .huwaCard(padding: 12)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding()
        .background(Theme.background)
    }

    func preview(_ activity: Activity) -> some View {
        VStack(alignment: .leading, spacing: Theme.spacingS) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(activity.category.uppercased())
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Theme.caramel)
                    Text(activity.title)
                        .font(.headline)
                        .foregroundStyle(Theme.ink)
                    Text(String(format: "★ %.1f (%d) · ", activity.rating, activity.reviewCount) + (activity.price == 0 ? "Free" : "From " + activity.price.bhdText))
                        .font(.footnote)
                        .foregroundStyle(Theme.ink2)
                    Text(String(format: "%.1f km away", distanceKm(from: origin, to: activity)))
                        .font(.footnote)
                        .foregroundStyle(Theme.ink2)
                }
                Spacer()
                Button {
                    selectedId = nil
                } label: {
                    Image(systemName: "xmark")
                        .foregroundStyle(Theme.ink2)
                        .frame(width: Theme.minTapSize, height: Theme.minTapSize)
                }
                .accessibilityLabel("Close")
            }
            HStack(spacing: Theme.spacingS) {
                Button("Directions", systemImage: "arrow.triangle.turn.up.right.diamond") {
                    let place = MKMapItem(location: CLLocation(latitude: activity.latitude, longitude: activity.longitude), address: nil)
                    place.name = activity.title
                    place.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving])
                }
                .buttonStyle(.huwa(.outline))
                NavigationLink("Details") {
                    ActivityDetailsView(activity: activity)
                }
                .buttonStyle(.huwa(.primary))
            }
        }
        .huwaCard()
        .padding()
    }
}

#Preview {
    NavigationStack {
        ActivityMapView(viewModel: .preview)
    }
    .environment(AuthViewModel.preview(0))
}
