//
//  EditCardView.swift
//

import SwiftUI

struct EditCardView: View {
    @State var card: SavedCard
    let viewModel: PaymentViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.spacingM) {
                    HStack(spacing: 12) {
                        Image(systemName: "creditcard")
                            .foregroundStyle(Theme.brown)
                        Text(card.title)
                            .font(.headline)
                            .foregroundStyle(Theme.ink)
                    }
                    Text("To use a different card number, add a new card and remove this one.")
                        .font(.caption)
                        .foregroundStyle(Theme.ink2)

                    HuwaTextField(title: "Name on card", text: $card.holderName, prompt: "e.g. Abbas Alasfoor", systemImage: "person")
                    HuwaTextField(title: "Expiry", text: $card.expiry, prompt: "MM/YY", systemImage: "calendar")
                        .keyboardType(.numbersAndPunctuation)
                }
                .padding()
                .frame(maxWidth: 700)
                .frame(maxWidth: .infinity)
            }
            .huwaScreenBackground()
            .navigationTitle("Edit card")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                }
            }
            .errorAlert($errorMessage)
        }
        .presentationDetents([.medium, .large])
    }

    func save() {
        if card.holderName.trimmingCharacters(in: .whitespaces).isEmpty {
            errorMessage = "Enter the name on the card."
            return
        }
        if !PaymentViewModel.isValidExpiry(card.expiry) {
            errorMessage = "Enter a valid expiry date (MM/YY)."
            return
        }
        do {
            try viewModel.save(card)        
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    EditCardView(card: PaymentViewModel.preview.cards[0], viewModel: .preview)
}
