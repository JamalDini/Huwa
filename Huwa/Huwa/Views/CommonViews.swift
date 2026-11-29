//
//  CommonViews.swift
//

import SwiftUI

/// Initials in a circle (profile pictures before Cloudinary upload).
struct AvatarView: View {
    let initials: String
    var size: CGFloat = 44

    var body: some View {
        Text(initials)
            .font(.system(size: size * 0.38, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(Theme.caramel, in: .circle)
            .accessibilityHidden(true)
    }
}

/// Small coloured capsule.
struct StatusBadge: View {
    let text: String
    var color: Color = Theme.brown
    var background: Color?

    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .foregroundStyle(color)
            .background(background ?? color.opacity(0.14), in: .capsule)
    }
}

/// Section header used in scrolling screens.
struct SectionHeader: View {
    let title: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        HStack {
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(Theme.ink)
            Spacer()
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.subheadline.weight(.semibold))
            }
        }
        .accessibilityAddTraits(.isHeader)
    }
}


#Preview("AvatarView") {
    HStack {
        AvatarView(initials: "SA")
        AvatarView(initials: "CS", size: 60)
    }
    .padding()
    .huwaScreenBackground()
}

#Preview("StatusBadge") {
    VStack(alignment: .leading, spacing: Theme.spacingS) {
        StatusBadge(text: "Arts & Crafts", color: Theme.ink, background: Theme.sand)
        StatusBadge(text: "Beginner", color: Theme.warning, background: Theme.warningBackground)
        StatusBadge(text: "Verified", color: Theme.success, background: Theme.successBackground)
        StatusBadge(text: "Rejected", color: Theme.error, background: Theme.errorBackground)
        StatusBadge(text: "Pending")
    }
    .padding()
    .huwaScreenBackground()
}

#Preview("SectionHeader") {
    VStack(spacing: Theme.spacingL) {
        SectionHeader(title: "Recommended for you", actionTitle: "See all") {}
        SectionHeader(title: "About this activity")
    }
    .padding()
    .huwaScreenBackground()
}
