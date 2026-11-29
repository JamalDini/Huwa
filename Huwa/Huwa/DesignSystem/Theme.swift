//
//  Theme.swift
//  Huwa 
//

//

import SwiftUI

enum Theme {
    /// #553321 light / lighter brown in dark mode. Also the app main/accent colour.
    static let brown = Color("BrandBrown")
    /// #E4D7C5 light / deep brown-grey in dark mode. For chips, tags, icon backgrounds.
    static let sand = Color("BrandSand")
    /// #B07A4F caramel highlight (For badges, progress).
    static let caramel = Color("BrandCaramel")
    /// Screen background (#F7F1E8 light / near-black in dark mode).
    static let background = Color("AppBackground")
    /// Cards and grouped rows.
    static let card = Color("CardBackground")
    /// Borders and dividers.
    static let line = Color("LineColor")
    /// Darker brown (pressed states).
    static let brownDark = Color("BrandBrownDark")

    // Text
    /// Main text.
    static let ink = Color("Ink")
    /// Secondary text and icons.
    static let ink2 = Color("Ink2")
    /// Hints, placeholders and small labels.
    static let ink3 = Color("Ink3")

    // Status colors
    static let success = Color("Success")
    static let successBackground = Color("SuccessBackground")
    static let error = Color("Error")
    static let errorBackground = Color("ErrorBackground")
    static let warning = Color("Warning")
    static let warningBackground = Color("WarningBackground")

    /// Cover behind activity images (caramel to brown gradient).
    static let coverGradient = LinearGradient(
        colors: [Color(red: 0.78, green: 0.56, blue: 0.38), Color(red: 0.55, green: 0.35, blue: 0.18)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Spacing sizes
    static let spacingXS: CGFloat = 4
    static let spacingS: CGFloat = 8
    static let spacingM: CGFloat = 16
    static let spacingL: CGFloat = 24

    /// Objects corner settings
    static let cornerRadius: CGFloat = 16
    /// Activity cards corner.
    static let largeCornerRadius: CGFloat = 20
    static let smallCornerRadius: CGFloat = 10

    /// Minimum touch target required based on Apple human interface guidelines.
    static let minTapSize: CGFloat = 44
}

extension View {
    /// Standard screen background (supports light and dark mode).
    func huwaScreenBackground() -> some View {
        background(Theme.background.ignoresSafeArea())
    }

    /// Rounded card container used by lists and detail screens.
    func huwaCard(padding: CGFloat = Theme.spacingM) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card, in: .rect(cornerRadius: Theme.cornerRadius))
    }
}


#Preview("Colours") {
    let colours: [(String, Color)] = [
        ("brown", Theme.brown), ("brownDark", Theme.brownDark), ("sand", Theme.sand), ("caramel", Theme.caramel),
        ("background", Theme.background), ("card", Theme.card), ("line", Theme.line),
        ("ink", Theme.ink), ("ink2", Theme.ink2), ("ink3", Theme.ink3),
        ("success", Theme.success), ("warning", Theme.warning), ("error", Theme.error)
    ]
    List(colours, id: \.0) { item in
        HStack {
            RoundedRectangle(cornerRadius: Theme.smallCornerRadius)
                .fill(item.1)
                .frame(width: 44, height: 44)
                .overlay(RoundedRectangle(cornerRadius: Theme.smallCornerRadius).strokeBorder(Theme.line))
            Text(item.0)
        }
    }
}
