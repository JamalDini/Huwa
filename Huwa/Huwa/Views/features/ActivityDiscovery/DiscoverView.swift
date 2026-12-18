//
//  DiscoverView.swift
//  Huwa
//

import SwiftUI

struct DiscoverView: View {
    @Environment(AuthViewModel.self) private var auth
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State var viewModel = DiscoverViewModel()
    @State private var searchText = ""
    @State private var category: String?
    @State private var filters = ActivityFilters()
    @State private var showFilters = false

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
                    // iPad: a grid of cards. iPhone: one row per activity.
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
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(for: Activity.self) { activity in
            ContentUnavailableView("Coming soon", systemImage: "hammer")
        }
        .sheet(isPresented: $showFilters) {
            FiltersSheet(filters: $filters, resultCount: results.count)
        }
        .onAppear {
            viewModel.startListening()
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
                    NotificationsView()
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

    // MARK: Actions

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
        DiscoverView(viewModel: .preview)
    }
    .environment(AuthViewModel.preview(0))
}

