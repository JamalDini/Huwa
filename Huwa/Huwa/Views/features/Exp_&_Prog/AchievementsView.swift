//
//  AchievementsView.swift
//

import SwiftUI

struct AchievementsView: View {
    @Environment(AuthViewModel.self) private var auth
    @State var viewModel = HobbyLogViewModel()
    @State private var selectedBadge: Badge?

    var body: some View {
        let points = auth.profile?.points ?? 0
        let rank = viewModel.rank(for: points)
        let next = viewModel.nextRank(after: rank)

        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                Text("\(viewModel.earnedBadges.count) of \(Badge.allBadges.count) badges")
                    .font(.title2.bold())
                    .foregroundStyle(Theme.ink)

                // Figma: Rank (tier card)
                VStack(alignment: .leading, spacing: Theme.spacingS) {
                    let tier = (Rank.allRanks.firstIndex(of: rank) ?? 0) + 1
                    Text("TIER \(tier) OF \(Rank.allRanks.count)")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Theme.sand)
                    Text(rank.title)
                        .font(.title.bold())
                    Text("\(points) pts · " + rank.perk)
                        .font(.subheadline)
                    if let next {
                        ProgressBar(value: Double(points - rank.minimumPoints) / Double(next.minimumPoints - rank.minimumPoints), fill: Theme.caramel, track: .white.opacity(0.25))
                        Text("\(next.minimumPoints - points) pts to " + next.title)
                            .font(.footnote)
                    }
                }
                .foregroundStyle(.white)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.brown, in: .rect(cornerRadius: Theme.largeCornerRadius))

                SectionHeader(title: "Your badges")
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: Theme.spacingM) {
                    ForEach(Badge.allBadges) { badge in
                        let earned = viewModel.hasEarned(badge)
                        Button {
                            selectedBadge = badge
                        } label: {
                            VStack(spacing: 6) {
                                Image(systemName: badge.symbol)
                                    .font(.title2)
                                    .foregroundStyle(earned ? .white : Theme.ink3)
                                    .frame(width: 64, height: 64)
                                    .background(earned ? Theme.caramel : Theme.sand, in: .circle)
                                Text(badge.title)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(Theme.ink)
                                    .multilineTextAlignment(.center)
                                Text(earned ? "Earned" : "\(min(viewModel.progress(for: badge), badge.target)) / \(badge.target)")
                                    .font(.caption2)
                                    .foregroundStyle(earned ? Theme.success : Theme.ink2)
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.plain)
                    }
                }

                SectionHeader(title: "Rank journey")
                ForEach(Rank.allRanks) { item in
                    HStack(spacing: 12) {
                        Image(systemName: points >= item.minimumPoints ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(points >= item.minimumPoints ? Theme.success : Theme.ink3)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.title + (item == rank ? " · You are here" : ""))
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Theme.ink)
                            Text("\(item.minimumPoints) pts · " + item.perk)
                                .font(.caption)
                                .foregroundStyle(Theme.ink2)
                        }
                    }
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .navigationTitle("Achievements")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if let id = auth.profile?.id {
                viewModel.startListening(userId: id)
            }
        }
        .sheet(item: $selectedBadge) { badge in
            VStack(spacing: Theme.spacingM) {
                CategoryIcon(symbol: badge.symbol, size: 80)
                Text(badge.title).font(.title2.bold())
                Text(badge.requirement)
                if let reward = badge.reward {
                    StatusBadge(text: "Reward: " + reward, color: Theme.success, background: Theme.successBackground)
                }
                if let earned = viewModel.earnedBadges.first(where: { $0.badgeId == badge.id }) {
                    Text("Earned on " + earned.date.shortDateText)
                    if let code = earned.rewardCode {
                        Text("Code: " + code).font(.headline.monospaced())
                    }
                }
            }
            .padding()
            .presentationDetents([.medium])
        }
    }
}

#Preview {
    NavigationStack {
        AchievementsView(viewModel: .preview)
    }
    .environment(AuthViewModel.preview(0))
}
