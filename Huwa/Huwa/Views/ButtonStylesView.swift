//
//  ButtonStylesView.swift
//

import SwiftUI

enum HuwaButtonKind {
    /// Main action on a screen (brown).
    case primary
    /// Second action next to a primary one (sand).
    case secondary
    /// Bordered, transparent background.
    case outline
    /// Cancel / delete / leave (red).
    case destructive
    /// Text-only button in the brand colour.
    case plain
}

struct HuwaButtonStyle: ButtonStyle {
    var kind: HuwaButtonKind = .primary
    var fullWidth = true

    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .lineLimit(1)
            .padding(.horizontal, 20)
            .frame(maxWidth: fullWidth ? CGFloat.infinity : nil, minHeight: 52)
            .foregroundStyle(foreground)
            .background(background, in: .rect(cornerRadius: 14))
            .overlay {
                if kind == .outline {
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(Theme.brown, lineWidth: 1.5)
                }
            }
            .contentShape(.rect(cornerRadius: 14))
            .opacity(isEnabled ? (configuration.isPressed ? 0.8 : 1) : 0.45)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }

    private var foreground: Color {
        switch kind {
        case .primary, .destructive: .white
        case .secondary, .outline, .plain: Theme.brown
        }
    }

    private var background: Color {
        switch kind {
        case .primary: Theme.brown
        case .secondary: Theme.sand
        case .destructive: Theme.error
        case .outline, .plain: .clear
        }
    }
}

extension ButtonStyle where Self == HuwaButtonStyle {
    static func huwa(_ kind: HuwaButtonKind = .primary, fullWidth: Bool = true) -> HuwaButtonStyle {
        HuwaButtonStyle(kind: kind, fullWidth: fullWidth)
    }
}


struct IconCircleButton: View {
    let systemImage: String

    let label: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.brown)
                .frame(width: Theme.minTapSize, height: Theme.minTapSize)
                .background(Theme.card, in: .circle)
                .overlay(Circle().strokeBorder(Theme.line, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(label))
    }
}

struct LoadingLabel: View {
    let title: String
    let isLoading: Bool

    var body: some View {
        if isLoading {
            ProgressView()
        } else {
            Text(title)
        }
    }
}

#Preview("Buttons") {
    VStack(spacing: Theme.spacingM) {
        Button("Primary") {}.buttonStyle(.huwa(.primary))
        Button("Secondary") {}.buttonStyle(.huwa(.secondary))
        Button("Outline") {}.buttonStyle(.huwa(.outline))
        Button("Destructive", role: .destructive) {}.buttonStyle(.huwa(.destructive))
        Button("Plain") {}.buttonStyle(.huwa(.plain))
        Button("Not full width") {}.buttonStyle(.huwa(.primary, fullWidth: false))
        Button("Disabled") {}.buttonStyle(.huwa(.primary)).disabled(true)
    }
    .padding()
    .huwaScreenBackground()
}

#Preview("IconCircleButton") {
    HStack {
        IconCircleButton(systemImage: "chevron.left", label: "Back") {}
        IconCircleButton(systemImage: "square.and.arrow.up", label: "Share") {}
        IconCircleButton(systemImage: "heart", label: "Save") {}
        IconCircleButton(systemImage: "bell", label: "Notifications") {}
    }
    .padding()
    .huwaScreenBackground()
}

#Preview("LoadingLabel") {
    VStack(spacing: Theme.spacingM) {
        Button {} label: { LoadingLabel(title: "Sign in", isLoading: false) }
            .buttonStyle(.huwa(.primary))
        Button {} label: { LoadingLabel(title: "Sign in", isLoading: true) }
            .buttonStyle(.huwa(.primary))
    }
    .padding()
    .huwaScreenBackground()
}
