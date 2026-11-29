//
//  ActivityCardView.swift
//
//

import SwiftUI


///
///     ActivityCard(activity: activity, distanceText: "3.2 km", isSaved: saved) { saved.toggle() }
struct ActivityCard: View {
    let activity: Activity
    /// e.g. "3.2 km". Leave empty to hide the distance.
    var distanceText: String?
    var isSaved = false
    /// Leave empty to hide the heart button.
    var onSave: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            RemoteImage(urlString: activity.imageURL, symbol: activity.symbol, height: 150)
                .overlay(alignment: .topLeading) {
                    if let distanceText {
                        Text(distanceText)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Theme.brown)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(.white, in: .capsule)
                            .padding(12)
                    }
                }
                .overlay(alignment: .topTrailing) {
                    if let onSave {
                        Button(action: onSave) {
                            Image(systemName: isSaved ? "heart.fill" : "heart")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(isSaved ? Theme.error : Theme.ink)
                                .frame(width: 32, height: 32)
                                .background(Theme.card, in: .circle)
                                .frame(width: Theme.minTapSize, height: Theme.minTapSize)
                        }
                        .buttonStyle(.plain)
                        .padding(6)
                        .accessibilityLabel(isSaved ? "Remove from saved" : "Save")
                    }
                }

            VStack(alignment: .leading, spacing: 6) {
                Text(activity.category.uppercased())
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Theme.caramel)
                Text(activity.title)
                    .font(.headline)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                ActivityInfoLine(activity: activity, distanceText: distanceText)
                Text(activity.price == 0 ? "Free" : "From " + activity.price.bhdText)
                    .font(.subheadline.bold())
                    .foregroundStyle(Theme.brown)
            }
            .padding(14)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card)
        .clipShape(.rect(cornerRadius: Theme.largeCornerRadius))
        .overlay(RoundedRectangle(cornerRadius: Theme.largeCornerRadius).strokeBorder(Theme.line, lineWidth: 1))
        .shadow(color: Theme.ink.opacity(0.08), radius: 12, y: 4)
    }
}

struct ActivityInfoLine: View {
    let activity: Activity
    var distanceText: String?

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "star.fill")
                .foregroundStyle(Theme.caramel)
                .accessibilityHidden(true)
            if activity.reviewCount == 0 {
                Text("New").fontWeight(.semibold).foregroundStyle(Theme.ink)
            } else {
                Text(activity.rating.formatted(.number.precision(.fractionLength(1))))
                    .fontWeight(.semibold)
                    .foregroundStyle(Theme.ink)
                Text("(\(activity.reviewCount))")
                    .foregroundStyle(Theme.ink2)
            }
            Text(details)
                .foregroundStyle(Theme.ink2)
                .lineLimit(1)
        }
        .font(.footnote)
    }

    private var details: String {
        if let distanceText {
            return "· " + activity.area + " · " + distanceText
        }
        return "· " + activity.area
    }
}

/// Compact list row for an activity (provider listings, search results).
struct ActivityRow: View {
    let activity: Activity

    var body: some View {
        HStack(spacing: 12) {
            CategoryIcon(symbol: activity.symbol)
            VStack(alignment: .leading, spacing: 4) {
                Text(activity.title)
                    .font(.headline)
                    .foregroundStyle(Theme.ink)
                Text(activity.providerName)
                    .font(.subheadline)
                    .foregroundStyle(Theme.ink2)
                ActivityInfoLine(activity: activity)
            }
            Spacer(minLength: 0)
            Text(activity.price.bhdText)
                .font(.subheadline.bold())
                .foregroundStyle(Theme.brown)
        }
    }
}

private let previewActivity = Activity(title: "Beginner Pottery Workshop", summary: "", category: "Arts & Crafts", symbol: "paintpalette", difficulty: .beginner, providerId: UUID(), providerName: "Clay Studio Bahrain", price: 15, durationMinutes: 120, capacity: 8, minimumAge: 12, area: "Adliya", address: "", latitude: 26.21, longitude: 50.59, imageURL: nil, included: [], rating: 4.8, reviewCount: 126, status: .approved, adminNote: nil)

#Preview("ActivityCard") {
    @Previewable @State var saved = false
    HStack(alignment: .top, spacing: Theme.spacingM) {
        ActivityCard(activity: previewActivity, distanceText: "3.2 km", isSaved: saved) { saved.toggle() }
        ActivityCard(activity: previewActivity)
    }
    .padding()
    .huwaScreenBackground()
}

#Preview("ActivityInfoLine") {
    VStack(alignment: .leading, spacing: Theme.spacingS) {
        ActivityInfoLine(activity: previewActivity, distanceText: "3.2 km")
        ActivityInfoLine(activity: previewActivity)
    }
    .padding()
    .huwaScreenBackground()
}

#Preview("ActivityRow") {
    ActivityRow(activity: previewActivity)
        .huwaCard()
        .padding()
        .huwaScreenBackground()
}
