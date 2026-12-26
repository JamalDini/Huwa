//
//  DiscoverView.swift
//  Huwa
//

import SwiftUI
import CoreLocation

struct DiscoverView: View {
    @Environment(AuthViewModel.self) private var auth
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State var viewModel = DiscoverViewModel()
    @State private var locationManager = LocationManager()
    @State private var searchText = ""
    @State private var category: String?
    @State private var filters = ActivityFilters()
    @State private var showFilters = false
    @State var eventsViewModel = EventsViewModel()              // Ahmed's events, for "This weekend's events"
    @State private var showMap = false
    @State private var showEvents = false

    var results: [Activity] {
        viewModel.results(searchText: searchText, category: category, interests: auth.profile?.interests ?? [], filters: filters)
    }

    var isSearching: Bool {
        !searchText.isEmpty || category != nil
    }

    var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good morning" }
        if hour < 17 { return "Good afternoon" }
        return "Good evening"
    }

    // Phone location, or the user's home area if location is not allowed.
    var origin: CLLocation {
        if let location = locationManager.location {
            return location
        }
        let area = BahrainArea.all.first { $0.name == auth.profile?.homeArea } ?? BahrainArea.all[0]
        return CLLocation(latitude: area.latitude, longitude: area.longitude)
    }

    // Activities inside the user's search radius, nearest first.
    var nearby: [Activity] {
        let radius = auth.profile?.searchRadiusKm ?? 10
        return viewModel.activities
            .filter { distanceKm(from: origin, to: $0) <= radius }
            .sorted { distanceKm(from: origin, to: $0) < distanceKm(from: origin, to: $1) }
    }

    // An activity in a category the user has not tried yet, nearest first.
    // Categories outside their interests come first, so it feels new.
    var newCategoryPick: Activity? {
        let interests = auth.profile?.interests ?? []
        let untried = viewModel.activities
            .filter { !viewModel.triedCategories.contains($0.category) }
            .sorted { distanceKm(from: origin, to: $0) < distanceKm(from: origin, to: $1) }
        return untried.first { !interests.contains($0.category) } ?? untried.first
    }

    var weekendEvents: [CommunityEvent] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let weekday = calendar.component(.weekday, from: today)
        let daysToSunday = weekday == 1 ? 7 : 8 - weekday
        guard let sunday = calendar.date(byAdding: .day, value: daysToSunday, to: today),
              let friday = calendar.date(byAdding: .day, value: -2, to: sunday) else { return [] }
        let start = max(Date(), friday)
        return eventsViewModel.upcoming.filter { $0.date >= start && $0.date < sunday }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                header

                SearchBar(text: $searchText) { showFilters = true }
                    .onSubmit { viewModel.logSearch(searchText) }
                CategoryChipBar(selection: $category)

                if isSearching {
                    Text("\(results.count) results")
                        .font(.title3.bold())
                        .foregroundStyle(Theme.ink)
                    if results.isEmpty {
                        ContentUnavailableView.search(text: searchText)
                    }

                    LazyVGrid(columns: sizeClass == .regular ? [GridItem(.adaptive(minimum: 200), spacing: Theme.spacingM)] : [GridItem(.flexible())], spacing: Theme.spacingM) {
                        ForEach(results) { activity in
                            NavigationLink(value: activity) {
                                if sizeClass == .regular {
                                    ActivityCard(activity: activity, isSaved: isSaved(activity)) {
                                        toggleSave(activity)
                                    }
                                } else {
                                    ActivityRow(activity: activity)
                                        .huwaCard(padding: 12)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                } else {
                    SectionHeader(title: "Recommended for you")
                    if let interests = auth.profile?.interests, !interests.isEmpty {
                        Text("Because you like " + interests.prefix(3).joined(separator: ", "))
                            .font(.footnote)
                            .foregroundStyle(Theme.ink2)
                    }
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: Theme.spacingM) {
                            ForEach(results) { activity in
                                NavigationLink(value: activity) {
                                    ActivityCard(activity: activity, isSaved: isSaved(activity)) {
                                        toggleSave(activity)
                                    }
                                    .frame(width: 250)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    trySomethingNew
                    nearYou
                    weekendSection
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(for: Activity.self) { activity in
            ActivityDetailsView(activity: activity)
        }
        .navigationDestination(isPresented: $showMap) {
            ActivityMapView()
        }
        .navigationDestination(isPresented: $showEvents) {
            EventsView()
        }
        .sheet(isPresented: $showFilters) {
            FiltersSheet(filters: $filters, resultCount: results.count)
        }
        .onAppear {
            viewModel.startListening()
            eventsViewModel.startListening()
            locationManager.request()
        }
        .task {
            if let id = auth.profile?.id {
                await viewModel.loadTriedCategories(userId: id)
            }
        }
        .errorAlert($viewModel.errorMessage)
    }

    var header: some View {
        VStack(alignment: .leading, spacing: Theme.spacingS) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(greeting + ", " + (auth.profile?.firstName ?? ""))
                        .font(.subheadline)
                        .foregroundStyle(Theme.ink2)
                    Text("Discover")
                        .font(.largeTitle.bold())
                        .foregroundStyle(Theme.ink)
                }
                Spacer()
                NavigationLink {
                    ContentUnavailableView("Coming soon", systemImage: "hammer")
                } label: {
                    Image(systemName: "bell")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Theme.brown)
                        .frame(width: Theme.minTapSize, height: Theme.minTapSize)
                        .background(Theme.card, in: .circle)
                        .overlay(Circle().strokeBorder(Theme.line))
                }
                .accessibilityLabel("Notifications")
                if let user = auth.profile {
                    if let photoURL = user.photoURL {
                        RemoteImage(urlString: photoURL, symbol: "person", height: 44)
                            .frame(width: 44, height: 44)
                            .clipShape(.circle)
                    } else {
                        AvatarView(initials: String(user.firstName.prefix(1) + user.lastName.prefix(1)))
                    }
                }
            }
            Label((auth.profile?.homeArea ?? "Bahrain") + " · within \(Int(auth.profile?.searchRadiusKm ?? 10)) km", systemImage: "mappin.and.ellipse")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Theme.ink)
        }
    }

    @ViewBuilder
    var nearYou: some View {
        if !nearby.isEmpty {
            SectionHeader(title: "Near you", actionTitle: "Open map") {
                showMap = true
            }
            ForEach(nearby.prefix(4)) { activity in
                NavigationLink(value: activity) {
                    HStack {
                        ActivityRow(activity: activity)
                        Text(String(format: "%.1f km", distanceKm(from: origin, to: activity)))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Theme.brown)
                    }
                    .huwaCard(padding: 12)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // Shows a list for a category the user has not tried yet.
    @ViewBuilder
    var trySomethingNew: some View {
        if let pick = newCategoryPick {
            SectionHeader(title: "Try something new")
            NavigationLink(value: pick) {
                HStack(spacing: 12) {
                    RemoteImage(urlString: pick.imageURL, symbol: pick.symbol, height: 84)
                        .frame(width: 84, height: 84)
                        .clipShape(.rect(cornerRadius: 12))
                    VStack(alignment: .leading, spacing: 4) {
                        Label("+100 pts · new category", systemImage: "sparkles")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Theme.caramel)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Theme.warningBackground, in: .capsule)
                        Text("You haven't tried " + pick.category + " yet")
                            .font(.headline)
                            .foregroundStyle(Theme.ink)
                        Text(pick.title + ", " + pick.area + String(format: " · %.1f km", distanceKm(from: origin, to: pick)))
                            .font(.caption)
                            .foregroundStyle(Theme.ink2)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 0)
                }
                .huwaCard(padding: 12)
            }
            .buttonStyle(.plain)
        }
    }

    @ViewBuilder
    var weekendSection: some View {
        SectionHeader(title: "This weekend's events", actionTitle: "Calendar") {
            showEvents = true
        }
        if weekendEvents.isEmpty {
            Text("No events this weekend yet.")
                .font(.subheadline)
                .foregroundStyle(Theme.ink2)
        }
        ForEach(weekendEvents.prefix(3)) { event in
            NavigationLink {
                EventDetailsView(event: event, viewModel: eventsViewModel)     // Ahmed
            } label: {
                HStack(spacing: 12) {
                    VStack(spacing: 0) {
                        Text(event.date.formatted(.dateTime.weekday(.abbreviated)).uppercased())
                            .font(.caption2.weight(.bold))
                        Text(event.date.formatted(.dateTime.day()))
                            .font(.title2.bold())
                    }
                    .foregroundStyle(Theme.ink)
                    .frame(width: 52, height: 56)
                    .background(Theme.sand, in: .rect(cornerRadius: 10))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(event.title)
                            .font(.headline)
                            .foregroundStyle(Theme.ink)
                        Text(event.locationName + " · " + event.date.formatted(date: .omitted, time: .shortened) + " · " + (event.ticketPrice == 0 ? "Free" : event.ticketPrice.bhdText))
                            .font(.caption)
                            .foregroundStyle(Theme.ink2)
                            .lineLimit(1)
                        Label("\(event.attendeeIds.count) going", systemImage: "person.2")
                            .font(.caption)
                            .foregroundStyle(Theme.ink2)
                    }
                    Spacer(minLength: 0)
                }
                .huwaCard(padding: 12)
            }
            .buttonStyle(.plain)
        }
    }

    func isSaved(_ activity: Activity) -> Bool {
        auth.profile?.savedActivityIds.contains(activity.id) ?? false
    }

    func toggleSave(_ activity: Activity) {
        do {
            try viewModel.toggleSave(activity, auth: auth)
        } catch {
            viewModel.errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    NavigationStack {
        DiscoverView(viewModel: .preview, eventsViewModel: .preview)
    }
    .environment(AuthViewModel.preview(0))
}
