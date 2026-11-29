//
//  Category.swift
//

import Foundation

struct Category: Identifiable, Hashable {
    let id = UUID()
    var name: String
    var symbol: String

    static let all = [
        Category(name: "Arts & Crafts", symbol: "paintpalette"),
        Category(name: "Outdoors", symbol: "mountain.2"),
        Category(name: "Water Sports", symbol: "water.waves"),
        Category(name: "Food & Cooking", symbol: "fork.knife"),
        Category(name: "Culture", symbol: "building.columns"),
        Category(name: "Wellness", symbol: "leaf"),
        Category(name: "Music", symbol: "music.note"),
        Category(name: "Sports", symbol: "figure.run"),
        Category(name: "Photography", symbol: "camera"),
        Category(name: "Cycling", symbol: "bicycle")
    ]
}
