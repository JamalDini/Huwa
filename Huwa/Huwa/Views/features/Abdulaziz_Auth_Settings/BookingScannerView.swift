//
//  BookingScannerView.swift
//

import SwiftUI
import VisionKit

struct BookingScannerView: View {
    var viewModel: ProviderViewModel
    var presetSessionId: String? = nil
    @Environment(\.dismiss) private var dismiss
    @State private var manualCode = ""
    @State private var result: ScanResult?
    @State private var isSaving = false
    @State private var sessionId: String?

    struct SessionChoice: Hashable {
        let id: String
        let title: String
        let date: Date
    }

    var sessionChoices: [SessionChoice] {
        let start = Calendar.current.startOfDay(for: Date())
        var seen = Set<String>()
        return viewModel.myBookings
            .filter { $0.status != .cancelled && $0.date >= start }
            .sorted { $0.date < $1.date }
            .compactMap { booking in
                guard !seen.contains(booking.sessionId) else { return nil }
                seen.insert(booking.sessionId)
                return SessionChoice(id: booking.sessionId, title: booking.activityTitle, date: booking.date)
            }
    }

    var selectedSession: SessionChoice? {
        sessionChoices.first { $0.id == sessionId }
    }

    var sessionBookings: [Booking] {
        viewModel.myBookings.filter { $0.sessionId == sessionId && ($0.status == .confirmed || $0.status == .completed) }
    }

    enum ScanResult {
        case checkedIn(Booking)
        case already(Booking)
        case notToday(Booking)
        case notValid(String)
    }

    var canScan: Bool {
        DataScannerViewController.isSupported && DataScannerViewController.isAvailable
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: Theme.spacingM) {
                if let selectedSession, presetSessionId != nil {

                    HStack(spacing: 8) {
                        Image(systemName: "calendar")
                            .foregroundStyle(Theme.brown)
                        Text(selectedSession.title)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Theme.ink)
                            .lineLimit(1)
                        Spacer(minLength: 8)
                        Text(selectedSession.date.formatted(.dateTime.day().month(.abbreviated).hour().minute()))
                            .font(.subheadline)
                            .foregroundStyle(Theme.ink2)
                            .lineLimit(1)
                    }
                    .padding(12)
                    .background(Theme.card, in: .rect(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.line))
                } else {
                    Menu {
                        ForEach(sessionChoices, id: \.self) { choice in
                            Button(choice.title + " · " + choice.date.shortDateTimeText) {
                                sessionId = choice.id
                                result = nil
                            }
                        }
                    } label: {
                        HStack {
                            Image(systemName: "calendar")
                            Text(selectedSession.map { $0.title + " · " + $0.date.shortDateTimeText } ?? "Choose a session")
                                .lineLimit(1)
                            Spacer()
                            Image(systemName: "chevron.down")
                        }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .padding(12)
                        .background(Theme.card, in: .rect(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.line))
                    }
                }
                if sessionId != nil {
                    let done = sessionBookings.filter { $0.status == .completed }
                    Text("Checked in \(done.count) of \(sessionBookings.count) bookings")
                        .font(.caption)
                        .foregroundStyle(Theme.ink2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                if canScan {
                    QRScannerView { code in
                        if result == nil && !isSaving && sessionId != nil { check(code) }     // one booking at a time
                    }
                    .clipShape(.rect(cornerRadius: Theme.cornerRadius))
                    .frame(maxHeight: 340)
                } else {
                    ContentUnavailableView("Camera not available", systemImage: "camera", description: Text("Type the booking code instead."))
                        .frame(maxHeight: 220)
                }

                HStack {
                    HuwaTextField(title: "Or type the booking code", text: $manualCode, prompt: "HUWA-XXXXX")
                        .textInputAutocapitalization(.characters)
                    Button("Check") { check(manualCode) }
                        .buttonStyle(.huwa(.outline, fullWidth: false))
                        .padding(.top, 22)
                        .disabled(manualCode.isEmpty || isSaving || sessionId == nil)
                }

                if let result {
                    resultCard(result)
                }
                Spacer()
            }
            .padding()
            .huwaScreenBackground()
            .onAppear {
                if sessionId == nil {
                    sessionId = presetSessionId ?? sessionChoices.first?.id
                }
            }
            .navigationTitle("Scan booking")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    func resultCard(_ result: ScanResult) -> some View {
        let (title, detail, color, symbol): (String, String, Color, String) = {
            switch result {
            case .checkedIn(let booking):
                return ("Checked in", booking.userName + " · \(booking.participants) " + (booking.participants == 1 ? "person" : "people") + " · " + booking.activityTitle, Theme.success, "checkmark.circle.fill")
            case .already(let booking):
                return ("Already checked in", booking.userName + " used this booking before.", Theme.warning, "exclamationmark.circle.fill")
            case .notToday(let booking):
                return ("Not today", "This booking is for " + booking.date.shortDateTimeText + ".", Theme.warning, "calendar.badge.exclamationmark")
            case .notValid(let reason):
                return ("Not valid", reason, Theme.error, "xmark.circle.fill")
            }
        }()
        return VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: symbol)
                .font(.headline)
                .foregroundStyle(color)
            Text(detail)
                .foregroundStyle(Theme.ink)
            Button("Scan next") {
                self.result = nil
                manualCode = ""
            }
            .buttonStyle(.huwa(.primary))
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(color.opacity(0.12), in: .rect(cornerRadius: Theme.cornerRadius))
    }

    func check(_ code: String) {
        let code = code.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard let booking = viewModel.myBookings.first(where: { $0.reference.uppercased() == code }) else {
            result = .notValid("This code is not a booking for your activities.")
            return
        }
        if let sessionId, booking.sessionId != sessionId {
            result = .notValid("This booking is for " + booking.activityTitle + " · " + booking.date.shortDateTimeText + ".")
            return
        }
        switch booking.status {
        case .completed:
            result = .already(booking)
        case .cancelled:
            result = .notValid("This booking was cancelled.")
        case .waitlisted, .pending:
            result = .notValid("This booking is on the waitlist, not confirmed.")
        case .confirmed:
            guard Calendar.current.isDateInToday(booking.date) || booking.date < Date() else {
                result = .notToday(booking)
                return
            }
            isSaving = true
            Task {
                do {
                    try await viewModel.setStatus(booking, to: .completed)    // same as "Mark attended"
                    result = .checkedIn(booking)
                } catch {
                    result = .notValid(error.localizedDescription)
                }
                isSaving = false
            }
        }
    }
}
