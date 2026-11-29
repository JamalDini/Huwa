//
//  Formatters.swift
//  Huwa · Shared core
//

import Foundation

extension Double {
    /// "Free" or "BHD 15.000" (Bahraini dinar uses 3 decimals places).
    var bhdText: String {
        self == 0 ? "Free" : "BHD " + formatted(.number.precision(.fractionLength(3)))
    }
}

extension Int {
    /// 90 = "1 h 30 min"
    var durationText: String {
        let hours = self / 60
        let minutes = self % 60
        switch (hours, minutes) {
        case (0, _): return "\(minutes) min"
        case (_, 0): return "\(hours) h"
        default: return "\(hours) h \(minutes) min"
        }
    }
}

extension Date {
    /// "Sat 15 Nov, 1:00 PM"
    var shortDateTimeText: String {
        formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).hour().minute())
    }

    /// "Sat 15 Nov"
    var shortDateText: String {
        formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated))
    }
}

extension String {
    var isValidEmail: Bool {
        let parts = split(separator: "@")
        return parts.count == 2 && parts[1].contains(".") && !parts[0].isEmpty
    }
}
