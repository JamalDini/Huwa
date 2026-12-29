//
//  ActivityDetailsView.swift
//  Huwa
//

import SwiftUI
import MapKit
import FirebaseAnalytics

struct ActivityDetailsView: View {
    let activity: Activity
    @Environment(AuthViewModel.self) private var auth
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State var viewModel = DiscoverViewModel()
    @State private var showBooking = false

    var isSaved: Bool {
        auth.profile?.savedActivityIds.contains(activity.id) ?? false
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                RemoteImage(urlString: activity.imageURL, symbol: activity.symbol, height: sizeClass == .regular ? 380 : 280)

                VStack(alignment: .leading, spacing: Theme.spacingM) {
                    HStack {
                        StatusBadge(text: activity.category, color: Theme.ink, background: Theme.sand)
                        StatusBadge(text: activity.difficulty.rawValue, color: Theme.warning, background: Theme.warningBackground)
                        StatusBadge(text: "✓ Verified", color: Theme.success, background: Theme.successBackground)
                    }
                    Text(activity.title)
                        .font(.largeTitle.bold())
                        .foregroundStyle(Theme.ink)
                    NavigationLink {
                        ReviewsView(activity: activity)
                    } label: {
                        ActivityInfoLine(activity: activity)
                    }

                    NavigationLink {
                        ProfileLoaderView(userId: activity.providerId)
                    } label: {
                        HStack(spacing: 12) {
                            AvatarView(initials: String(activity.providerName.prefix(2)).uppercased())
                            VStack(alignment: .leading, spacing: 2) {
                                Text(activity.providerName)
                                    .font(.headline)
                                    .foregroundStyle(Theme.ink)
                                Text("Activity Provider")
                                    .font(.footnote)
                                    .foregroundStyle(Theme.ink2)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundStyle(Theme.ink3)
                        }
                        .huwaCard(padding: 12)
                        .overlay(RoundedRectangle(cornerRadius: Theme.cornerRadius).stroke(Theme.line))
                    }
                    .buttonStyle(.plain)

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 150))], spacing: Theme.spacingS) {
                        InfoTile(systemImage: "clock", title: "Duration", value: activity.durationMinutes.durationText)
                        InfoTile(systemImage: "person.2", title: "Group size", value: "Max \(activity.capacity) people")
                        InfoTile(systemImage: "person", title: "Age", value: activity.minimumAge == 0 ? "All ages" : "\(activity.minimumAge) years +")
                        InfoTile(systemImage: "mappin", title: "Area", value: activity.area)
                    }

                    SectionHeader(title: "About this activity")
                    Text(activity.summary)
                        .foregroundStyle(Theme.ink2)

                    if !activity.included.isEmpty {
                        SectionHeader(title: "What's included")
                        ForEach(activity.included, id: \.self) { item in
                            Label {
                                Text(item)
                                    .foregroundStyle(Theme.ink)
                            } icon: {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(Theme.brown)       
                            }
                        }
                    }

                    SectionHeader(title: "Location")
                    VStack(alignment: .leading, spacing: Theme.spacingS) {
                        Label(activity.address + ", " + activity.area, systemImage: "mappin.and.ellipse")
                            .foregroundStyle(Theme.ink)
                        Button("Directions", systemImage: "arrow.triangle.turn.up.right.diamond") {
                            openDirections()
                        }
                        .buttonStyle(.huwa(.outline, fullWidth: false))
                    }
                    .huwaCard()

                    SectionHeader(title: "Cancellation policy")
                    Text("Free cancellation up to 24 hours before the session.")
                        .font(.subheadline)
                        .foregroundStyle(Theme.ink2)
                }
                .padding(.horizontal)
            }
            .padding(.bottom)
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .ignoresSafeArea(edges: .top)
        .huwaScreenBackground()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ShareLink(item: activity.title + " on Huwa: " + activity.summary)
            Button(isSaved ? "Saved" : "Save", systemImage: isSaved ? "heart.fill" : "heart") {
                toggleSave()
            }
        }
        .safeAreaInset(edge: .bottom) {
            PriceBar(price: activity.price, buttonTitle: "Check availability") {
                showBooking = true
            }
        }
        .navigationDestination(isPresented: $showBooking) {
            BookingView(activity: activity)
        }
        .errorAlert($viewModel.errorMessage)
        .onAppear {
            Analytics.logEvent(AnalyticsEventViewItem, parameters: [AnalyticsParameterItemName: activity.title, AnalyticsParameterItemCategory: activity.category])
        }
    }

    func toggleSave() {
        do {
            try viewModel.toggleSave(activity, auth: auth)
        } catch {
            viewModel.errorMessage = error.localizedDescription
        }
    }

    func openDirections() {
        let place = MKMapItem(location: CLLocation(latitude: activity.latitude, longitude: activity.longitude), address: nil)
        place.name = activity.title
        place.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving])
    }
}

#Preview {
    NavigationStack {
        ActivityDetailsView(activity: SampleData.pottery, viewModel: .preview)
    }
    .environment(AuthViewModel.preview(0))
}
