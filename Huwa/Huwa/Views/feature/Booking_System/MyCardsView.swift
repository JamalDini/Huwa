//
//  MyCardsView.swift
//

import SwiftUI

struct MyCardsView: View {
    @Environment(AuthViewModel.self) private var auth
    @State var viewModel = PaymentViewModel()
    @State private var editingCard: SavedCard?
    @State private var cardToRemove: SavedCard?
    @State private var showRemove = false
    @State private var showAdd = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                if viewModel.cards.isEmpty {
                    ContentUnavailableView("No saved cards", systemImage: "creditcard", description: Text("Cards you save when you pay will show here."))
                } else {
                    ForEach(viewModel.cards) { card in
                        cardRow(card)
                    }
                }

                Button("Add a card", systemImage: "plus") {
                    showAdd = true
                }
                .buttonStyle(.huwa(.secondary))

                Label("Only the last 4 digits of a card are saved. The full number and the CVV are never saved.", systemImage: "lock.shield")
                    .font(.caption)
                    .foregroundStyle(Theme.ink2)
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .navigationTitle("Payment methods")
        .errorAlert($viewModel.errorMessage)
        .sheet(item: $editingCard) { card in
            EditCardView(card: card, viewModel: viewModel)
        }
        .sheet(isPresented: $showAdd) {
            AddCardView(viewModel: viewModel)
        }
        .confirmationDialog("Remove this card?", isPresented: $showRemove, titleVisibility: .visible, presenting: cardToRemove) { card in
            Button("Remove", role: .destructive) {
                viewModel.delete(card)
            }
        } message: { card in
            Text(card.title + " will be removed from your saved cards.")
        }
        .onAppear {
            if let id = auth.profile?.id {
                viewModel.listenToCards(userId: id)
            }
        }
        .onDisappear {
            viewModel.stopListening()
        }
    }

    func cardRow(_ card: SavedCard) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "creditcard")
                .foregroundStyle(Theme.brown)
            VStack(alignment: .leading, spacing: 2) {
                Text(card.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                Text("Expires " + card.expiry + " · " + card.holderName)
                    .font(.caption)
                    .foregroundStyle(Theme.ink2)
            }
            Spacer()
            Menu {
                Button("Edit", systemImage: "pencil") {
                    editingCard = card
                }
                Button("Remove", systemImage: "trash", role: .destructive) {
                    cardToRemove = card
                    showRemove = true
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.title3)
                    .foregroundStyle(Theme.ink2)
                    .frame(minWidth: Theme.minTapSize, minHeight: Theme.minTapSize)
            }
            .accessibilityLabel("Card options")
        }
        .huwaCard(padding: 12)
    }
}

/// Add a card without paying.
struct AddCardView: View {
    let viewModel: PaymentViewModel
    @Environment(AuthViewModel.self) private var auth
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var number = ""
    @State private var expiry = ""
    @State private var cvv = ""
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.spacingM) {
                    HuwaTextField(title: "Name on card", text: $name, prompt: "e.g. Abbas Alasfoor", systemImage: "person")
                    HuwaTextField(title: "Card number", text: $number, prompt: "1234 5678 9012 3456", systemImage: "creditcard")
                        .keyboardType(.numberPad)
                    HStack(spacing: Theme.spacingS) {
                        HuwaTextField(title: "Expiry", text: $expiry, prompt: "MM/YY", systemImage: "calendar")
                            .keyboardType(.numbersAndPunctuation)
                        HuwaTextField(title: "CVV", text: $cvv, prompt: "123", systemImage: "lock", isSecure: true)
                            .keyboardType(.numberPad)
                    }
                    Text("The CVV is only checked, it is never saved.")
                        .font(.caption)
                        .foregroundStyle(Theme.ink2)
                }
                .padding()
                .frame(maxWidth: 700)
                .frame(maxWidth: .infinity)
            }
            .huwaScreenBackground()
            .navigationTitle("Add a card")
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
    }

    func save() {
        guard let userId = auth.profile?.id else { return }
        if let problem = viewModel.checkNewCard(name: name, number: number, expiry: expiry, cvv: cvv) {
            errorMessage = problem
            return
        }
        let digits = number.filter { $0.isNumber }
        let card = SavedCard(userId: userId, holderName: name, brand: PaymentViewModel.brand(of: digits), last4: String(digits.suffix(4)), expiry: expiry)
        do {
            try viewModel.save(card)
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview("Payment methods") {
    NavigationStack {
        MyCardsView(viewModel: .preview)
    }
    .environment(AuthViewModel.preview(0))
}

#Preview("Add a card") {
    AddCardView(viewModel: .preview)
        .environment(AuthViewModel.preview(0))
}
