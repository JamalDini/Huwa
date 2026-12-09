//
//  SavedActivitiesView.swift
//  Huwa
//
//  Created by BP-36-201-08 on 09/12/2026.
//

import SwiftUI

struct SavedActivitiesView: View {
    @Environment(AuthViewModel.self) private var auth
    @State var viewModel = DiscoverViewModel()

    var saved: [Activity] {
        let ids = auth.profile?.savedActivityIds ?? []
        return viewModel.activities.filter { ids.contains($0.id) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                Text("\(saved.count) saved")
                    .font(.subheadline)
                    .foregroundStyle(Theme.ink2)
                if saved.isEmpty {
                    ContentUnavailableView("Nothing saved yet", systemImage: "heart", description: Text("Tap the heart on an activity to save it."))
                }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 320), alignment: .top)], spacing: Theme.spacingM) {
                    ForEach(saved) { activity in
                        NavigationLink {
                            ContentUnavailableView("Coming soon", systemImage: "hammer")
                        } label: {
                            HStack(spacing: 12) {
                                RemoteImage(urlString: activity.imageURL, symbol: activity.symbol, height: 72)
                                    .frame(width: 72, height: 72)
                                    .clipShape(.rect(cornerRadius: Theme.smallCornerRadius))
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(activity.category.uppercased())
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(Theme.caramel)
                                    Text(activity.title)
                                        .font(.headline)
                                        .foregroundStyle(Theme.ink)
                                    ActivityInfoLine(activity: activity)
                                    Text(activity.price == 0 ? "Free" : "From " + activity.price.bhdText)
                                        .font(.subheadline.bold())
                                        .foregroundStyle(Theme.brown)
                                }
                                Spacer()
                                Button {
                                    unsave(activity)
                                } label: {
                                    Image(systemName: "heart.fill")
                                        .foregroundStyle(Theme.error)
                                        .frame(width: Theme.minTapSize, height: Theme.minTapSize)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Remove from saved")
                            }
                            .huwaCard(padding: 12)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .navigationTitle("Saved")
        .onAppear { viewModel.startListening() }
        .errorAlert($viewModel.errorMessage)
    }

    func unsave(_ activity: Activity) {
        do {
            try viewModel.toggleSave(activity, auth: auth)
        } catch {
            viewModel.errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    let auth = AuthViewModel.preview(0)
    auth.profile?.savedActivityIds = [SampleData.kayak.id]
    return NavigationStack {
        SavedActivitiesView(viewModel: .preview)
    }
    .environment(auth)
}
