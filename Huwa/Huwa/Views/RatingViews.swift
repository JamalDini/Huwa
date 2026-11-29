//
//  RatingViews.swift
//

import SwiftUI

struct RatingLabel: View {
    let rating: Double
    let count: Int

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "star.fill")
                .foregroundStyle(Theme.caramel)
            if count == 0 {
                Text("New")
            } else {
                Text(rating.formatted(.number.precision(.fractionLength(1))))
                    .fontWeight(.semibold)
                Text("(\(count))")
                    .foregroundStyle(Theme.ink2)
            }
        }
        .font(.caption)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(accessibilityText))
    }

    private var accessibilityText: String {
        guard count > 0 else { return "No reviews yet" }
        let value = rating.formatted(.number.precision(.fractionLength(1)))
        return "Rated \(value) out of 5, \(count) reviews"
    }
}

/// Five stars. Pass a binding to make it tappable (writing a review, rating a log entry).
struct StarRating: View {
    @Binding var rating: Int
    var size: CGFloat = 28
    var isEditable = true

    var body: some View {
        HStack(spacing: 6) {
            ForEach(1...5, id: \.self) { star in
                Image(systemName: star <= rating ? "star.fill" : "star")
                    .font(.system(size: size))
                    .foregroundStyle(star <= rating ? Theme.caramel : Theme.ink3)
                    .frame(minWidth: Theme.minTapSize, minHeight: Theme.minTapSize)
                    .contentShape(.rect)
                    .onTapGesture {
                        if isEditable { rating = star }
                    }
                    .accessibilityHidden(true)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Rating")
        .accessibilityValue("\(rating) of 5 stars")
        .accessibilityAdjustableAction { direction in
            guard isEditable else { return }
            if direction == .increment {
                rating = min(5, rating + 1)
            } else if direction == .decrement {
                rating = max(1, rating - 1)
            }
        }
    }
}


#Preview("RatingLabel") {
    VStack(alignment: .leading, spacing: Theme.spacingS) {
        RatingLabel(rating: 4.8, count: 126)
        RatingLabel(rating: 0, count: 0)
    }
    .padding()
    .huwaScreenBackground()
}

#Preview("StarRating") {
    @Previewable @State var stars = 3
    VStack(spacing: Theme.spacingM) {
        StarRating(rating: $stars)
        StarRating(rating: .constant(4), size: 18, isEditable: false)
    }
    .padding()
    .huwaScreenBackground()
}
