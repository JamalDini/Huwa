//
//  CategoryIconView.swift
//

import SwiftUI

// Small sand square with a symbol (list rows, info tiles).
struct CategoryIcon: View {
    let symbol: String
    var size: CGFloat = 56

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: size * 0.42, weight: .medium))
            .foregroundStyle(Theme.brown)
            .frame(width: size, height: size)
            .background(Theme.sand, in: .rect(cornerRadius: size * 0.25))
            .accessibilityHidden(true)
    }
}

// Shown when an activity has no photo yet.
struct CoverView: View {
    let symbol: String
    var height: CGFloat = 150

    var body: some View {
        ZStack {
            Theme.coverGradient
            Circle()
                .fill(.white.opacity(0.10))
                .frame(width: height * 0.9)
                .offset(x: height * 0.55, y: -height * 0.3)
            Circle()
                .fill(.white.opacity(0.07))
                .frame(width: height * 0.8)
                .offset(x: -height * 0.6, y: height * 0.4)
            Image(systemName: symbol)
                .font(.system(size: height * 0.32, weight: .light))
                .foregroundStyle(.white)
        }
        .frame(height: height)
        .frame(maxWidth: .infinity)
        .clipped()
        .accessibilityHidden(true)
    }
}

// Loads a Cloudinary/remote image, falling back to `CoverView`.
// Tries again (up to 2 times) if loading fails.
struct RemoteImage: View {
    let urlString: String?
    let symbol: String
    var height: CGFloat = 160
    @State private var retryCount = 0

    var body: some View {
        if let urlString, let url = URL(string: urlString) {
            // The empty box decides the size (screen width × height), and the photo fills it.
            // Without it, a wide photo makes the whole page wider than the screen.
            Color.clear
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .overlay {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image.resizable().scaledToFill()
                        case .failure:
                            CoverView(symbol: symbol, height: height)
                                .onAppear {
                                    if retryCount < 2 { retryCount += 1 }
                                }
                        default:
                            CoverView(symbol: symbol, height: height)
                        }
                    }
                    .id("\(urlString)-\(retryCount)")   // new id = load again
                }
                .clipped()
        } else {
            CoverView(symbol: symbol, height: height)
        }
    }
}

#Preview("CategoryIcon") {
    HStack {
        CategoryIcon(symbol: "paintpalette")
        CategoryIcon(symbol: "camera", size: 34)
    }
    .padding()
    .huwaScreenBackground()
}

#Preview("CoverView") {
    CoverView(symbol: "paintpalette")
}

#Preview("RemoteImage") {
    VStack {
        RemoteImage(urlString: nil, symbol: "water.waves", height: 150)
        RemoteImage(urlString: "https://picsum.photos/600/400", symbol: "camera", height: 150)
    }
}
