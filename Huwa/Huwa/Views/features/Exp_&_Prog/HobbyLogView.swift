//
//  HobbyLogView.swift
//

import SwiftUI

struct HobbyLogView: View {
    @Environment(AuthViewModel.self) private var auth
    @State var viewModel = HobbyLogViewModel()
    @State private var showAdd = false
    @State private var searchText = ""
    @State private var onlyVerified: Bool?          
    var shownEntries: [ExperienceEntry] {
        viewModel.experiences.filter { entry in
            (searchText.isEmpty || entry.title.localizedCaseInsensitiveContains(searchText)) &&
            (onlyVerified == nil || entry.isVerified == onlyVerified)
        }
    }


    var months: [(title: String, entries: [ExperienceEntry])] {
        let groups = Dictionary(grouping: shownEntries) { $0.date.formatted(.dateTime.month(.wide).year()) }
        return groups
            .map { (title: $0.key, entries: $0.value.sorted { $0.date > $1.date }) }
            .sorted { ($0.entries.first?.date ?? Date()) > ($1.entries.first?.date ?? Date()) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                HStack {
                    Text("My Hobby Log")
                        .font(.largeTitle.bold())
                        .foregroundStyle(Theme.ink)
                    Spacer()
                    Button {
                        showAdd = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(.white)
                            .frame(width: Theme.minTapSize, height: Theme.minTapSize)
                            .background(Theme.brown, in: .circle)
                    }
                    .accessibilityLabel("Add experience")
                }

                #if DEBUG
                Button("Upload samples", systemImage: "icloud.and.arrow.up") {
                    do {
                        try SampleData.uploadBookings()
                        try SampleData.uploadExperiences()
                    } catch {
                        viewModel.errorMessage = error.localizedDescription
                    }
                }
                .font(.footnote)
                #endif

                rankCard

                HStack(spacing: Theme.spacingS) {
                    stat("\(viewModel.experiences.count)", "Completed")
                    stat("\(Set(viewModel.experiences.map { $0.category }).count) / \(Category.all.count)", "Categories")
                    stat("\(viewModel.totalHours) h", "Time spent")
                }

                HStack(spacing: Theme.spacingS) {
                    SearchBar(text: $searchText, prompt: "Search your log")
                    Menu {
                        Button("All") { onlyVerified = nil }
                        Button("Verified") { onlyVerified = true }
                        Button("Personal") { onlyVerified = false }
                    } label: {
                        Label(onlyVerified == nil ? "All" : (onlyVerified == true ? "Verified" : "Personal"), systemImage: "chevron.down")
                            .font(.subheadline.weight(.medium))
                            .padding(.horizontal, 14)
                            .frame(height: 44)
                            .background(Theme.card, in: .capsule)
                            .overlay(Capsule().strokeBorder(Theme.line))
                    }
                }

                if shownEntries.isEmpty {
                    ContentUnavailableView("No experiences yet", systemImage: "book", description: Text("Tap + to log your first one."))
                }
                ForEach(months, id: \.title) { month in
                    Text(month.title.uppercased())
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.ink2)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 320), alignment: .top)], spacing: Theme.spacingM) {
                        ForEach(month.entries) { entry in
                            NavigationLink {
                                ExperienceDetailsView(entry: entry, viewModel: viewModel)
                            } label: {
                                entryRow(entry)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            if let id = auth.profile?.id {
                viewModel.startListening(userId: id)
            }
        }
        .errorAlert($viewModel.errorMessage)
        .sheet(isPresented: $showAdd) {
            NavigationStack {
                AddExperienceView(viewModel: viewModel)
            }
        }
    }

   
    var rankCard: some View {
        let points = auth.profile?.points ?? 0
        let rank = viewModel.rank(for: points)
        let next = viewModel.nextRank(after: rank)
        return NavigationLink {
            ContentUnavailableView("Coming soon", systemImage: "hammer")   //  AchievementsView(viewModel: viewModel)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "crown.fill")
                    .foregroundStyle(.white)
                    .frame(width: 48, height: 48)
                    .background(Theme.brown, in: .circle)
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(rank.title)
                            .font(.headline)
                            .foregroundStyle(Theme.ink)
                        Spacer()
                        Text("\(points) pts")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Theme.ink)
                    }
                    if let next {
                        ProgressBar(value: Double(points - rank.minimumPoints) / Double(next.minimumPoints - rank.minimumPoints))
                        Text("\(next.minimumPoints - points) pts to " + next.title)
                            .font(.caption)
                            .foregroundStyle(Theme.ink2)
                    }
                }
                Image(systemName: "chevron.right")
                    .foregroundStyle(Theme.ink3)
            }
            .huwaCard()
        }
        .buttonStyle(.plain)
    }

    func stat(_ value: String, _ title: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(.title2.bold())
                .foregroundStyle(Theme.ink)
            Text(title)
                .font(.caption)
                .foregroundStyle(Theme.ink2)
        }
        .huwaCard(padding: 12)
    }

    func entryRow(_ entry: ExperienceEntry) -> some View {
        HStack(spacing: 12) {
            RemoteImage(urlString: entry.photoURLs.first, symbol: Category.all.first { $0.name == entry.category }?.symbol ?? "star", height: 64)
                .frame(width: 64, height: 64)
                .clipShape(.rect(cornerRadius: Theme.smallCornerRadius))
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.title)
                    .font(.headline)
                    .foregroundStyle(Theme.ink)
                Label(entry.date.shortDateText + " · " + entry.durationMinutes.durationText, systemImage: "calendar")
                    .font(.caption)
                    .foregroundStyle(Theme.ink2)
                HStack(spacing: 6) {
                    if entry.isVerified {
                        StatusBadge(text: "✓ Verified", color: Theme.success, background: Theme.successBackground)
                    } else {
                        StatusBadge(text: "Personal", color: Theme.ink, background: Theme.sand)
                    }
                    if entry.rating > 0 {
                        Text(String(repeating: "★", count: entry.rating) + String(repeating: "☆", count: 5 - entry.rating))
                            .font(.caption2)
                            .foregroundStyle(Theme.caramel)
                            .accessibilityLabel("\(entry.rating) of 5 stars")
                    }
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundStyle(Theme.ink3)
        }
        .huwaCard(padding: 12)
    }
}

#Preview {
    NavigationStack {
        HobbyLogView(viewModel: .preview)
    }
    .environment(AuthViewModel.preview(0))
}
