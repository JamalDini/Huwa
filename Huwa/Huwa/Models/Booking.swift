//
//  Booking.swift
//

import Foundation

struct Booking: Identifiable, Hashable, Codable {
    var id: String = UUID().uuidString
    var activityId: String
    var activityTitle: String
    var sessionId: String
    var providerId: String
    var userId: String
    var userName: String
    var date: Date
    var participants: Int
    var totalPrice: Double
    var paymentMethod: PaymentMethod
    var status: BookingStatus
    // Booking number shown to the user, e.g. "HUW-1042"
    var reference: String
}

enum BookingStatus: String, CaseIterable, Codable {
    case pending = "Pending"
    case confirmed = "Confirmed"
    case waitlisted = "Waitlisted"
    case cancelled = "Cancelled"
    case completed = "Completed"
}

enum PaymentMethod: String, CaseIterable, Codable {
    case card = "Card"
    case benefitPay = "BenefitPay"
    case applePay = "Apple Pay"
    case payAtVenue = "Pay at venue"
    case free = "Free"
}
