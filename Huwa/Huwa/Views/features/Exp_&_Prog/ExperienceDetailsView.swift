//
//  ExperienceDetailsView.swift
//

import SwiftUI

struct ExperienceDetailsView: View {
    let entry: ExperienceEntry
    var viewModel: HobbyLogViewModel
    @Environment(AuthViewModel.self) private var auth
    @Environment(\.dismiss) private var dismiss
    @State private var notes = ""
    @State private var isPublic = false
    @State private var showDelete = false
    @State private var showShare = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                RemoteImage(urlString: entry.photoURLs.first, symbol: Category.all.first { $0.name == entry.category }?.symbol ?? "star", height: 220)
                    .clipShape(.rect(cornerRadius: Theme.cornerRadius))

                HStack {
                    if entry.isVerified {
                        StatusBadge(text: "✓ Verified booking", color: Theme.success, background: Theme.successBackground)
                    } else {
                        StatusBadge(text: "Personal", color: Theme.ink, background: Theme.sand)
                    }
                    StatusBadge(text: entry.category, color: Theme.ink, background: Theme.sand)
                }
                Text(entry.title)
                    .font(.largeTitle.bold())
                    .foregroundStyle(Theme.ink)
                if entry.rating > 0 {
                    Text(String(repeating: "★", count: entry.rating) + String(repeating: "☆", count: 5 - entry.rating))
                        .font(.body)
                        .foregroundStyle(Theme.caramel)
                        .accessibilityLabel("\(entry.rating) of 5 stars")
                }

                VStack(alignment: .leading, spacing: Theme.spacingM) {
                    row("calendar", "When", entry.date.formatted(date: .abbreviated, time: .omitted) + " · " + entry.durationMinutes.durationText)
                    row("mappin.and.ellipse", "Where", entry.locationName)
                }
                .huwaCard()

                if entry.points > 0 {                       
                    Label("+\(entry.points) pts", systemImage: "sparkles")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.caramel)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.warningBackground, in: .rect(cornerRadius: Theme.cornerRadius))
                }

                SectionHeader(title: "My notes")
                TextField("Notes", text: $notes, axis: .vertical)
                    .lineLimit(3...8)
                    .padding(14)
                    .background(Theme.card, in: .rect(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.line))

                Toggle(isOn: $isPublic) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Visible on my public profile")
                        Text("Notes are never shared")
                            .font(.caption)
                            .foregroundStyle(Theme.ink2)
                    }
                }
                .tint(Theme.brown)
                .huwaCard()

                Button("Save changes") { save() }
                    .buttonStyle(.huwa(.secondary))
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: Theme.spacingS) {
                Button("Delete", systemImage: "trash") { showDelete = true }
                    .buttonStyle(.huwa(.outline))
                Button("Share", systemImage: "square.and.arrow.up") { showShare = true }
                    .buttonStyle(.huwa(.primary))
            }
            .padding()
            .background(Theme.card)
        }
        .sheet(isPresented: $showShare) {
            ShareExperienceView(entry: entry)
        }
        .confirmationDialog("Delete this experience? You will lose its \(entry.points) points.", isPresented: $showDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                Task {
                    try? await viewModel.delete(entry, auth: auth)
                    dismiss()
                }
            }
        }
        .onAppear {
            notes = entry.notes
            isPublic = entry.isPublic
        }
    }

    func row(_ icon: String, _ title: String, _ value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(Theme.brown)
                .frame(width: 36, height: 36)
                .background(Theme.sand, in: .rect(cornerRadius: Theme.smallCornerRadius))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(Theme.ink2)
                Text(value)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.ink)
            }
        }
    }

    func save() {
        var changed = entry
        changed.notes = notes
        changed.isPublic = isPublic
        try? viewModel.update(changed)
        dismiss()
    }
}

#Preview {
    NavigationStack {
        ExperienceDetailsView(entry: SampleData.kayakLog, viewModel: .preview)
    }
    .environment(AuthViewModel.preview(0))
}
