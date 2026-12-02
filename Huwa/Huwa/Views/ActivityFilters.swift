//
//  ActivityFilters.swift
//  Huwa
//
//

import SwiftUI

enum SortOption: String, CaseIterable {
    case relevance = "Relevance"
    case rating = "Top rated"
    case popular = "Most reviewed"
    case priceLow = "Price: low to high"
    case priceHigh = "Price: high to low"
}

struct ActivityFilters {
    var maxPrice = 50.0
    var onlyFree = false
    var difficulty: Difficulty?
    var minRating = 0.0 
    var sort = SortOption.relevance

    func apply(to list: [Activity]) -> [Activity] {
        var result = list.filter { $0.price <= maxPrice }
        if onlyFree {
            result = result.filter { $0.price == 0 }
        }
        if minRating > 0 {
            result = result.filter { $0.rating >= minRating }
        }
        if let difficulty {
            result = result.filter { $0.difficulty == difficulty }
        }
        switch sort {
        case .relevance: break
        case .rating: result.sort { $0.rating > $1.rating }
        case .popular: result.sort { $0.reviewCount > $1.reviewCount }
        case .priceLow: result.sort { $0.price < $1.price }
        case .priceHigh: result.sort { $0.price > $1.price }
        }
        return result
    }
}
