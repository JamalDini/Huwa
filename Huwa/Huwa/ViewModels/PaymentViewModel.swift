//
//  PaymentViewModel.swift
//

import Foundation
import Observation
import FirebaseFirestore
import FirebaseAnalytics

@Observable
class PaymentViewModel {
    var cards: [SavedCard] = []
    var isPaying = false
    var errorMessage: String?

    /// Test card that is always declined.
    static let declinedCard = "4000000000000002"

    @ObservationIgnored var isPreview = false
    @ObservationIgnored private var listener: ListenerRegistration?
    private var db: Firestore { Firestore.firestore() }

    

    func listenToCards(userId: String) {
        guard !isPreview, listener == nil else { return }
        listener = db.collection("savedCards")
            .whereField("userId", isEqualTo: userId)
            .addSnapshotListener { [weak self] snapshot, error in
                if let error {
                    self?.errorMessage = error.localizedDescription
                    return
                }
                self?.cards = (snapshot?.documents ?? []).compactMap { try? $0.data(as: SavedCard.self) }
            }
    }

    func stopListening() {
        listener?.remove()
        listener = nil
    }

    /// Adds a new card, or saves the changes to a card (same id = same document).
    func save(_ card: SavedCard) throws {
        guard !isPreview else {
            cards.removeAll { $0.id == card.id }
            cards.append(card)
            return
        }
        try db.collection("savedCards").document(card.id).setData(from: card)
    }

    func delete(_ card: SavedCard) {
        guard !isPreview else {
            cards.removeAll { $0.id == card.id }
            return
        }
        db.collection("savedCards").document(card.id).delete()
    }

    // MARK: Checking a new card

    /// Returns a message if something is wrong, or nil if the card is OK.
    func checkNewCard(name: String, number: String, expiry: String, cvv: String) -> String? {
        let digits = number.filter { $0.isNumber }
        if name.trimmingCharacters(in: .whitespaces).isEmpty {
            return "Enter the name on the card."
        }
        if digits.count != 16 || !Self.passesLuhn(digits) {
            return "The card number isn't valid."
        }
        if !Self.isValidExpiry(expiry) {
            return "Enter a valid expiry date (MM/YY)."
        }
        if cvv.count != 3 || !cvv.allSatisfy({ $0.isNumber }) {
            return "The CVV must be 3 digits."
        }
        return nil
    }

    static func brand(of digits: String) -> String {
        if digits.hasPrefix("4") { return "Visa" }
        if digits.hasPrefix("5") { return "Mastercard" }
        return "Card"
    }

    /// The Luhn check that real card numbers pass (e.g. 4242 4242 4242 4242).
    static func passesLuhn(_ digits: String) -> Bool {
        var sum = 0
        for (index, character) in digits.reversed().enumerated() {
            guard var value = character.wholeNumberValue else { return false }
            if index % 2 == 1 {
                value *= 2
                if value > 9 { value -= 9 }
            }
            sum += value
        }
        return sum % 10 == 0
    }

    /// "MM/YY", not in the past.
    static func isValidExpiry(_ text: String) -> Bool {
        let parts = text.split(separator: "/")
        guard parts.count == 2, let month = Int(parts[0]), let year = Int(parts[1]),
              (1...12).contains(month) else { return false }
        let now = Calendar.current.dateComponents([.month, .year], from: Date())
        let thisYear = (now.year ?? 2026) % 100
        let thisMonth = now.month ?? 1
        return year > thisYear || (year == thisYear && month >= thisMonth)
    }

    // MARK: Paying (simulated)

    /// Waits 2 seconds like a real payment. Returns true if it went through.
    func pay(amount: Double, last4: String) async -> Bool {
        isPaying = true
        defer { isPaying = false }
        try? await Task.sleep(for: .seconds(2))
        if last4 == String(Self.declinedCard.suffix(4)) {
            errorMessage = "Your card was declined. Try another card."
            return false
        }
        Analytics.logEvent("payment_simulated", parameters: ["amount": amount])
        return true
    }
}

extension PaymentViewModel {
    static var preview: PaymentViewModel {
        let viewModel = PaymentViewModel()
        viewModel.isPreview = true
        viewModel.cards = [SavedCard(userId: "sample-abbas", holderName: "Abbas Alasfoor", brand: "Visa", last4: "4242", expiry: "12/28")]
        return viewModel
    }
}
