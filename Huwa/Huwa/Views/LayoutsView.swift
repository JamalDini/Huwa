//
//  LayoutsView.swift
//  Huwa · Shared components
//

import SwiftUI

/// Tile with an icon, a small label and a value.
///

struct InfoTile: View {
    let systemImage: String
    let title: String
    let value: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.subheadline)
                .foregroundStyle(Theme.brown)
                .frame(width: 34, height: 34)
                .background(Theme.sand, in: .rect(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(Theme.ink3)
                Text(value)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.ink)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: .rect(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Theme.line, lineWidth: 1))
        .accessibilityElement(children: .combine)
    }
}

/// Bottom bar with the price and a main button
///
struct PriceBar: View {
    let price: Double
    var unit = "per person"
    let buttonTitle: String
    let action: () -> Void

    var body: some View {
        HStack(spacing: Theme.spacingM) {
            VStack(alignment: .leading, spacing: 2) {
                Text(price.bhdText)
                    .font(.title3.bold())
                    .foregroundStyle(Theme.ink)
                Text(unit)
                    .font(.caption)
                    .foregroundStyle(Theme.ink2)
            }
            Button(buttonTitle, action: action)
                .buttonStyle(.huwa(.primary))
        }
        .padding(.horizontal, Theme.spacingM)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(Theme.card)
        .overlay(alignment: .top) {
            Rectangle().fill(Theme.line).frame(height: 1)
        }
    }
}

/// Thin rounded progress bar (for: challenges, badge progress). The value of the bar goes from 0 to 1.
struct ProgressBar: View {
    let value: Double
    var height: CGFloat = 6
    var fill: Color = Theme.caramel
    var track: Color = Theme.line

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(track)
                Capsule().fill(fill)
                    .frame(width: proxy.size.width * min(max(value, 0), 1))
            }
        }
        .frame(height: height)
        .accessibilityElement()
        .accessibilityValue("\(Int(value * 100)) percent")
    }
}

/// Step bar for the multi-step signup form.
///
struct StepProgress: View {
    let step: Int
    let total: Int
    var title: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 5) {
                ForEach(1...total, id: \.self) { index in
                    Capsule()
                        .fill(index <= step ? Theme.brown : Theme.line)
                        .frame(height: 5)
                }
            }
            Text(label)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.caramel)
        }
        .accessibilityElement(children: .combine)
    }

    private var label: String {
        if let title {
            return "Step \(step) of \(total): \(title)"
        }
        return "Step \(step) of \(total)"
    }
}

#Preview("InfoTile") {
    HStack(spacing: Theme.spacingS) {
        InfoTile(systemImage: "clock", title: "Duration", value: "2 hours")
        InfoTile(systemImage: "person.2", title: "Group size", value: "Max 8 people")
    }
    .padding()
    .huwaScreenBackground()
}

#Preview("PriceBar") {
    VStack {
        Spacer()
        PriceBar(price: 15, buttonTitle: "Check availability") {}
    }
    .huwaScreenBackground()
}

#Preview("ProgressBar") {
    VStack(spacing: Theme.spacingM) {
        ProgressBar(value: 0.25)
        ProgressBar(value: 0.5)
        ProgressBar(value: 1, fill: Theme.success)
    }
    .padding()
    .huwaScreenBackground()
}

#Preview("StepProgress") {
    VStack(spacing: Theme.spacingL) {
        StepProgress(step: 1, total: 2, title: "Your details")
        StepProgress(step: 2, total: 2, title: "Your interests")
    }
    .padding()
    .huwaScreenBackground()
}
