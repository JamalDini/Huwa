//
//  FormComponentsView.swift
//

import SwiftUI

/// Labelled text field (Figma: Field). Secure fields get an eye button to show the password.
struct HuwaTextField: View {
    let title: String
    @Binding var text: String
    var prompt: String = ""
    var systemImage: String?
    var isSecure = false
    /// Small grey hint under the field.
    var helperText: String?
    /// Red message under the field. Replaces the helper text.
    var errorMessage: String?

    @State private var showPassword = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Theme.ink2)

            HStack(spacing: 10) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .foregroundStyle(Theme.ink2)
                        .accessibilityHidden(true)
                }
                if isSecure && !showPassword {
                    SecureField(title, text: $text, prompt: Text(prompt).foregroundStyle(Theme.ink3))
                } else {
                    TextField(title, text: $text, prompt: Text(prompt).foregroundStyle(Theme.ink3))
                }
                if isSecure {
                    Button {
                        showPassword.toggle()
                    } label: {
                        Image(systemName: showPassword ? "eye.slash" : "eye")
                            .foregroundStyle(Theme.ink2)
                            .frame(width: Theme.minTapSize, height: Theme.minTapSize)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(showPassword ? "Hide password" : "Show password")
                }
            }
            .foregroundStyle(Theme.ink)
            .padding(.leading, 14)
            .padding(.trailing, isSecure ? 4 : 14)
            .frame(minHeight: 50)
            .background(Theme.card, in: .rect(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(errorMessage == nil ? Theme.line : Theme.error, lineWidth: 1)
            )

            if let errorMessage {
                Label(errorMessage, systemImage: "exclamationmark.circle")
                    .font(.caption)
                    .foregroundStyle(Theme.error)
            } else if let helperText {
                Text(helperText)
                    .font(.caption)
                    .foregroundStyle(Theme.ink3)
            }
        }
    }
}

/// Capsule used for categories and filters.
/// Selected = brown with white text. Not selected = light with a border.
struct ChipView: View {
    let title: String
    var systemImage: String?
    var isSelected = false
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .foregroundStyle(isSelected ? Color.white : Theme.ink2)
                }
                Text(title)
            }
            .font(.subheadline.weight(.medium))
            .foregroundStyle(isSelected ? Color.white : Theme.ink)
            .padding(.horizontal, 14)
            .frame(height: 34)
            .background(isSelected ? Theme.brown : Theme.card, in: .capsule)
            .overlay(Capsule().strokeBorder(isSelected ? Color.clear : Theme.line, lineWidth: 1))
            .padding(.vertical, 5)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Horizontal row of category chips. Selected will take the category name, no choice = the first chip "For you".
struct CategoryChipBar: View {
    @Binding var selection: String?
    var allTitle = "For you"
    var allSymbol = "sparkles"

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Theme.spacingS) {
                ChipView(title: allTitle, systemImage: allSymbol, isSelected: selection == nil) {
                    selection = nil
                }
                ForEach(Category.all) { category in
                    ChipView(title: category.name, systemImage: category.symbol,
                             isSelected: selection == category.name) {
                        selection = category.name
                    }
                }
            }
        }
    }
}

/// Sand search field with a brown filter button
///
struct SearchBar: View {
    @Binding var text: String
    var prompt = "Search hobbies or places"
    /// Leave empty to hide the filter button.
    var onFilter: (() -> Void)?

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Theme.ink2)
                .accessibilityHidden(true)
            TextField("Search", text: $text, prompt: Text(prompt).foregroundStyle(Theme.ink2))
                .foregroundStyle(Theme.ink)
                .submitLabel(.search)
            if let onFilter {
                Button(action: onFilter) {
                    Image(systemName: "slider.horizontal.3")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(Theme.brown, in: .rect(cornerRadius: 9))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Filters")
            }
        }
        .padding(.leading, 14)
        .padding(.trailing, onFilter == nil ? 14 : 0)
        .frame(height: 44)
        .background(Theme.sand, in: .rect(cornerRadius: 12))
    }
}

/// Square checkbox with a label, e.g. "I agree to the Terms".
///
struct Checkbox: View {
    @Binding var isOn: Bool
    let label: String

    var body: some View {
        Button {
            isOn.toggle()
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "checkmark")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .opacity(isOn ? 1 : 0)
                    .frame(width: 22, height: 22)
                    .background(isOn ? Theme.brown : Theme.card, in: .rect(cornerRadius: 6))
                    .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(isOn ? Color.clear : Theme.line, lineWidth: 1.5))
                Text(label)
                    .font(.subheadline)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .frame(minHeight: Theme.minTapSize)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

#Preview("HuwaTextField") {
    @Previewable @State var email = ""
    @Previewable @State var password = ""
    VStack(spacing: Theme.spacingM) {
        HuwaTextField(title: "Email", text: $email, prompt: "you@example.com", systemImage: "envelope")
        HuwaTextField(title: "Password", text: $password, prompt: "At least 8 characters",
                      systemImage: "lock", isSecure: true,
                      helperText: "At least 8 characters, including a number")
        HuwaTextField(title: "Confirm password", text: $password, prompt: "Re-enter password",
                      systemImage: "lock", isSecure: true, errorMessage: "Passwords do not match")
    }
    .padding()
    .huwaScreenBackground()
}

#Preview("ChipView") {
    HStack {
        ChipView(title: "For you", systemImage: "sparkles", isSelected: true)
        ChipView(title: "Arts", systemImage: "paintpalette")
        ChipView(title: "10 km")
    }
    .padding()
    .huwaScreenBackground()
}

#Preview("CategoryChipBar") {
    @Previewable @State var selection: String? = nil
    VStack(alignment: .leading) {
        CategoryChipBar(selection: $selection)
        Text("Selected: \(selection ?? "For you")")
    }
    .padding()
    .huwaScreenBackground()
}

#Preview("SearchBar") {
    @Previewable @State var query = ""
    VStack(spacing: Theme.spacingM) {
        SearchBar(text: $query) {}
        SearchBar(text: $query, prompt: "Search events")
    }
    .padding()
    .huwaScreenBackground()
}

#Preview("Checkbox") {
    @Previewable @State var agreed = false
    Checkbox(isOn: $agreed, label: "I agree to the Terms of Use and Privacy Policy.")
        .padding()
        .huwaScreenBackground()
}
