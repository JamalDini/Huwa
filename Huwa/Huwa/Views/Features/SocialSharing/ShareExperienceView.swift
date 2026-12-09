//
//  ShareExperienceView.swift
//  Huwa
//
//  Figma: Share-Preview, Share-Done
//

import SwiftUI

struct ShareExperienceView: View {
    let entry: ExperienceEntry
    @State var viewModel = SocialViewModel()
    @Environment(AuthViewModel.self) private var auth
    @Environment(\.dismiss) private var dismiss
    @State private var includePhoto = true
    @State private var includeRating = true
    @State private var includeArea = true
    @State private var includeNotes = false
    @State private var posted = false

    
    var shareText: String {
        var text = (auth.profile?.firstName ?? "I") + " completed " + entry.title
        text += "\n" + entry.category + " · " + entry.durationMinutes.durationText
        if includeRating && entry.rating > 0 { text += "\n" + String(repeating: "★", count: entry.rating) }
        if includeArea && !entry.locationName.isEmpty { text += "\n" + entry.locationName }
        if includeNotes && !entry.notes.isEmpty { text += "\n" + entry.notes }
        return text
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.spacingM) {
                    if posted {
                        Label("Shared to your feed.", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(Theme.success)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Theme.successBackground, in: .rect(cornerRadius: Theme.cornerRadius))
                    }

                    // Preview card
                    VStack(alignment: .leading, spacing: Theme.spacingS) {
                        if includePhoto {
                            RemoteImage(urlString: entry.photoURLs.first, symbol: Category.all.first { $0.name == entry.category }?.symbol ?? "star", height: 150)
                                .clipShape(.rect(cornerRadius: Theme.smallCornerRadius))
                        }
                        Text(shareText)
                            .foregroundStyle(Theme.ink)
                    }
                    .huwaCard()

                    Text("Choose what to include")
                        .font(.headline)
                    VStack(spacing: 0) {
                        toggle("Photo", $includePhoto)
                        Divider()
                        toggle("My rating", $includeRating)
                        Divider()
                        toggle("Area (never exact location)", $includeArea)
                        Divider()
                        toggle("Private notes", $includeNotes)
                    }
                    .huwaCard(padding: 0)

                    HStack(spacing: Theme.spacingS) {
                        ShareLink(item: shareText) {
                            Label("Messages & more", systemImage: "square.and.arrow.up")
                        }
                        .buttonStyle(.huwa(.secondary))
                        .simultaneousGesture(TapGesture().onEnded {
                            viewModel.logShare()
                        })
                    }
                }
                .padding()
            }
            .huwaScreenBackground()
            .safeAreaInset(edge: .bottom) {
                Button(posted ? "Posted" : "Post to my Huwa feed", systemImage: "person.3") {
                    postToFeed()
                }
                .buttonStyle(.huwa(.primary))
                .disabled(posted)
                .padding()
                .background(Theme.card)
            }
            .navigationTitle("Share experience")
            .navigationBarTitleDisplayMode(.inline)
            .errorAlert($viewModel.errorMessage)
            .toolbar {
                Button("Done") { dismiss() }
            }
        }
    }

    func toggle(_ title: String, _ value: Binding<Bool>) -> some View {
        Toggle(title, isOn: value)
            .tint(Theme.brown)
            .padding()
    }

    func postToFeed() {
        guard let me = auth.profile else { return }
        do {
            try viewModel.post(entry, text: shareText, me: me)
            posted = true
        } catch {
            viewModel.errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    ShareExperienceView(entry: SampleData.kayakLog, viewModel: .preview)
        .environment(AuthViewModel.preview(0))
}
