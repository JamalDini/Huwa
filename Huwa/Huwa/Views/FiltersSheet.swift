//
//  FiltersSheet.swift
//  Huwa
//
//  Created by BP-36-201-08 on 09/12/2026.
//

import SwiftUI

struct FiltersSheet: View {
    @Binding var filters: ActivityFilters
    var resultCount: Int?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.spacingL) {
                    group("Price per person") {
                        Slider(value: $filters.maxPrice, in: 0...50, step: 5)
                            .tint(Theme.brown)
                        HStack {
                            Text("BHD 0")
                            Spacer()
                            Text("Up to " + filters.maxPrice.bhdText)
                        }
                        .font(.footnote)
                        .foregroundStyle(Theme.ink2)
                        Toggle("Free only", isOn: $filters.onlyFree)
                            .tint(Theme.brown)
                    }

                    group("Difficulty") {
                        HStack(spacing: Theme.spacingS) {
                            ChipView(title: "Any", isSelected: filters.difficulty == nil) { filters.difficulty = nil }
                            ForEach(Difficulty.allCases, id: \.self) { level in
                                ChipView(title: level.rawValue, isSelected: filters.difficulty == level) { filters.difficulty = level }
                            }
                        }
                    }

                    group("Rating & sort") {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), alignment: .leading)], alignment: .leading, spacing: 8) {
                            ChipView(title: "4.5+ ★", isSelected: filters.minRating == 4.5) {
                                filters.minRating = filters.minRating == 4.5 ? 0 : 4.5
                            }
                            ForEach(SortOption.allCases, id: \.self) { option in
                                ChipView(title: option.rawValue, isSelected: filters.sort == option) { filters.sort = option }
                            }
                        }
                    }
                }
                .padding()
                .frame(maxWidth: 700)
                .frame(maxWidth: .infinity)
            }
            .huwaScreenBackground()
            .safeAreaInset(edge: .bottom) {
                Button(resultCount.map { "Show \($0) results" } ?? "Show results") {
                    dismiss()
                }
                .buttonStyle(.huwa(.primary))
                .padding()
                .background(Theme.card)
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Reset") { filters = ActivityFilters() }
                }
            }
        }
        .presentationDetents([.large])
    }

    func group<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.spacingS) {
            Text(title)
                .font(.headline)
                .foregroundStyle(Theme.ink)
            content()
        }
    }
}

#Preview {
    FiltersSheet(filters: .constant(ActivityFilters()), resultCount: 12)
}
