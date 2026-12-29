//
//  TicketScannerView.swift
//

import SwiftUI
import VisionKit
import FirebaseFirestore

struct EventCheckIn: Codable {
    var eventId: String
    var userId: String
    var date: Date

    static var isPreview: Bool {
        ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1"
    }

    static func save(eventId: String, userId: String) throws {
        guard !isPreview else { return }
        let checkIn = EventCheckIn(eventId: eventId, userId: userId, date: Date())
        try Firestore.firestore().collection("eventCheckIns").document(eventId + "_" + userId).setData(from: checkIn)
    }

    static func load(eventId: String) async -> Set<String> {
        guard !isPreview else { return [] }
        let snapshot = try? await Firestore.firestore().collection("eventCheckIns")
            .whereField("eventId", isEqualTo: eventId)
            .getDocuments()
        let list = (snapshot?.documents ?? []).compactMap { try? $0.data(as: EventCheckIn.self) }
        return Set(list.map { $0.userId })
    }
}

struct TicketScannerView: View {
    let event: CommunityEvent
    let attendees: [AppUser]
    var checkedIn: Set<String>
    var onCheckedIn: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var manualCode = ""
    @State private var result: ScanResult?
    @State private var errorMessage: String?

    enum ScanResult {
        case valid(AppUser)
        case already(AppUser)
        case invalid
    }

    var canScan: Bool {
        DataScannerViewController.isSupported && DataScannerViewController.isAvailable
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: Theme.spacingM) {
                if canScan {
                    QRScannerView { code in
                        if result == nil { check(code) }
                    }
                    .clipShape(.rect(cornerRadius: Theme.cornerRadius))
                    .frame(maxHeight: 340)
                } else {
                    ContentUnavailableView("Camera not available", systemImage: "camera", description: Text("Type the code under the QR instead."))
                        .frame(maxHeight: 220)
                }

                HStack {
                    HuwaTextField(title: "Or type the code", text: $manualCode, prompt: "EVT-XXXX-XXXX")
                        .textInputAutocapitalization(.characters)
                    Button("Check") { check(manualCode) }
                        .buttonStyle(.huwa(.outline, fullWidth: false))
                        .padding(.top, 22)
                        .disabled(manualCode.isEmpty)
                }

                if let result {
                    resultCard(result)
                }
                Spacer()
            }
            .padding()
            .huwaScreenBackground()
            .navigationTitle("Scan tickets")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .errorAlert($errorMessage)
        }
    }

    func resultCard(_ result: ScanResult) -> some View {
        let (title, detail, color, symbol): (String, String, Color, String) = {
            switch result {
            case .valid(let user):
                return ("Valid ticket", user.firstName + " " + user.lastName + " is checked in.", Theme.success, "checkmark.circle.fill")
            case .already(let user):
                return ("Already checked in", user.firstName + " " + user.lastName + " used this ticket before.", Theme.warning, "exclamationmark.circle.fill")
            case .invalid:
                return ("Not valid", "This code is not a ticket for " + event.title + ".", Theme.error, "xmark.circle.fill")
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
        guard let person = attendees.first(where: { event.ticketCode(for: $0.id) == code }) else {
            result = .invalid
            return
        }
        if checkedIn.contains(person.id) {
            result = .already(person)
            return
        }
        do {
            try EventCheckIn.save(eventId: event.id, userId: person.id)
            onCheckedIn(person.id)
            result = .valid(person)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
