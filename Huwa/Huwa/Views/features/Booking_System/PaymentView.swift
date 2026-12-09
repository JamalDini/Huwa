//
//  PaymentView.swift
//  Huwa
//

import SwiftUI

struct PaymentView: View {
    let amount: Double
    let onPaid: () -> Void
    @Environment(AuthViewModel.self) private var auth
    @Environment(\.dismiss) private var dismiss
    @State var viewModel = PaymentViewModel()
    @State private var selectedCard: SavedCard?
    @State private var useNewCard = false
    @State private var name = ""
    @State private var number = ""
    @State private var expiry = ""
    @State private var cvv = ""
    @State private var saveCard = true
    @State private var editingCard: SavedCard?
    @State private var cardToRemove: SavedCard?
    @State private var showRemove = false

    /// No saved card chosen, so the form is used.
    var isNewCard: Bool {
        useNewCard || selectedCard == nil
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.spacingM) {
                    VStack(spacing: 4) {
                        Text("Amount to pay")
                            .font(.subheadline)
                            .foregroundStyle(Theme.ink2)
                        Text(amount.bhdText)
                            .font(.largeTitle.bold())
                            .foregroundStyle(Theme.ink)
                    }
                    .frame(maxWidth: .infinity)
                    .huwaCard()

                    if !viewModel.cards.isEmpty {
                        Text("Saved cards")
                            .font(.headline)
                        ForEach(viewModel.cards) { card in
                            cardRow(card)
                        }
                        Button("Use a new card", systemImage: "plus") {
                            useNewCard = true
                            selectedCard = nil
                        }
                        .font(.subheadline.weight(.medium))
                    }

                    if isNewCard {
                        newCardForm
                    }

                    Label("This is a payment simulator. No real money is taken. Test card: 4242 4242 4242 4242", systemImage: "info.circle")
                        .font(.caption)
                        .foregroundStyle(Theme.ink2)
                }
                .padding()
                .frame(maxWidth: 700)
                .frame(maxWidth: .infinity)
            }
            .huwaScreenBackground()
            .safeAreaInset(edge: .bottom) {
                payButton
            }
            .navigationTitle("Pay by card")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .disabled(viewModel.isPaying)
                }
            }
            .errorAlert($viewModel.errorMessage)
            .sheet(item: $editingCard) { card in
                EditCardView(card: card, viewModel: viewModel)
            }
            .confirmationDialog("Remove this card?", isPresented: $showRemove, titleVisibility: .visible, presenting: cardToRemove) { card in
                Button("Remove", role: .destructive) {
                    if selectedCard?.id == card.id {
                        selectedCard = nil
                    }
                    viewModel.delete(card)
                }
            } message: { card in
                Text(card.title + " will be removed from your saved cards.")
            }
            .interactiveDismissDisabled(viewModel.isPaying)
            .onAppear {
                if let id = auth.profile?.id {
                    viewModel.listenToCards(userId: id)
                }
                selectedCard = viewModel.cards.first
            }
            .onChange(of: viewModel.cards) {
                // Keep the chosen card up to date after an edit
                if let id = selectedCard?.id {
                    selectedCard = viewModel.cards.first { $0.id == id }
                }
                
                if selectedCard == nil && !useNewCard {
                    selectedCard = viewModel.cards.first
                }
            }
            .onDisappear {
                viewModel.stopListening()
            }
        }
    }

    

    func cardRow(_ card: SavedCard) -> some View {
        let isSelected = !useNewCard && selectedCard?.id == card.id
        return HStack(spacing: 12) {
            Button {
                selectedCard = card
                useNewCard = false
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: isSelected ? "largecircle.fill.circle" : "circle")
                        .foregroundStyle(isSelected ? Theme.brown : Theme.ink2)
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
                }
            }
            .buttonStyle(.plain)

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
        .overlay {
            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                .stroke(isSelected ? Theme.brown : Theme.line, lineWidth: isSelected ? 2 : 1)
        }
    }

    var newCardForm: some View {
        VStack(alignment: .leading, spacing: Theme.spacingM) {
            Text("Card details")
                .font(.headline)
            HuwaTextField(title: "Name on card", text: $name, prompt: "e.g. Abbas Alasfoor", systemImage: "person")
            HuwaTextField(title: "Card number", text: $number, prompt: "1234 5678 9012 3456", systemImage: "creditcard")
                .keyboardType(.numberPad)
            HStack(spacing: Theme.spacingS) {
                HuwaTextField(title: "Expiry", text: $expiry, prompt: "MM/YY", systemImage: "calendar")
                    .keyboardType(.numbersAndPunctuation)
                HuwaTextField(title: "CVV", text: $cvv, prompt: "123", systemImage: "lock", isSecure: true)
                    .keyboardType(.numberPad)
            }
            Checkbox(isOn: $saveCard, label: "Save this card for next time")
        }
    }

    var payButton: some View {
        Button {
            Task { await pay() }
        } label: {
            if viewModel.isPaying {
                ProgressView()
                    .tint(.white)
            } else {
                Text("Pay " + amount.bhdText)
            }
        }
        .buttonStyle(.huwa(.primary))
        .disabled(viewModel.isPaying)
        .padding()
        .background(Theme.card)
        .overlay(alignment: .top) {
            Divider()
        }
    }


    func pay() async {
        guard let userId = auth.profile?.id else { return }
        var newCard: SavedCard?
        let last4: String

        if let card = selectedCard, !isNewCard {
            last4 = card.last4
        } else {
            if let problem = viewModel.checkNewCard(name: name, number: number, expiry: expiry, cvv: cvv) {
                viewModel.errorMessage = problem
                return
            }
            let digits = number.filter { $0.isNumber }
            last4 = String(digits.suffix(4))
            // Only the last 4 digits are saved
            newCard = SavedCard(userId: userId, holderName: name, brand: PaymentViewModel.brand(of: digits), last4: last4, expiry: expiry)
        }

        let paid = await viewModel.pay(amount: amount, last4: last4)
        guard paid else { return }

        if let newCard, saveCard {
            try? viewModel.save(newCard)
        }
        onPaid()        // BookingView 
        dismiss()
    }
}

#Preview("Saved card") {
    PaymentView(amount: 15.5, onPaid: {}, viewModel: .preview)
        .environment(AuthViewModel.preview(0))
}

#Preview("New card") {
    PaymentView(amount: 15.5, onPaid: {})
        .environment(AuthViewModel.preview(0))
}
