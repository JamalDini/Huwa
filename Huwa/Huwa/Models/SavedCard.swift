//
//  SavedCard.swift
//

import Foundation

struct SavedCard: Identifiable, Hashable, Codable {
    var id: String = UUID().uuidString
    var userId: String
    var holderName: String
    var brand: String
    var last4: String
    var expiry: String

    /// e.g. "Visa •••• 4242"
    var title: String {
        brand + " •••• " + last4
    }
}
