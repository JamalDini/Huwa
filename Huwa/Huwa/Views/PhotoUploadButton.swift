//
//  PhotoUploadButton.swift
//  Huwa
//
//  Pick a photo, upload it with CloudinaryManager, and get its link.
//
//      @State private var photoURL: String?
//      PhotoUploadButton(imageURL: $photoURL)
//

import SwiftUI
import PhotosUI

struct PhotoUploadButton: View {
    @Binding var imageURL: String?
    var title = "Add photo"

    @State private var selection: PhotosPickerItem?
    @State private var isUploading = false
    @State private var errorMessage: String?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacingS) {
            if let imageURL {
                RemoteImage(urlString: imageURL, symbol: "photo", height: 140)
                    .clipShape(.rect(cornerRadius: Theme.smallCornerRadius))
            }
            PhotosPicker(selection: $selection, matching: .images) {
                LoadingLabel(title: imageURL == nil ? title : "Change photo", isLoading: isUploading)
            }
            .buttonStyle(.huwa(.secondary))
            .disabled(isUploading)
        }
        .onChange(of: selection) {
            Task { await upload() }
        }
        .errorAlert($errorMessage)
    }

    private func upload() async {
        guard let selection else { return }
        isUploading = true
        defer { isUploading = false }
        do {
            guard let data = try await selection.loadTransferable(type: Data.self),
                  let image = UIImage(data: data) else {
                throw CloudinaryError.invalidImage
            }
            imageURL = try await CloudinaryManager.shared.uploadImage(image)
        } catch {
            errorMessage = "Could not upload the photo. Check your internet and try again."
        }
    }
}

#Preview {
    PhotoUploadButton(imageURL: .constant(nil))
        .padding()
}
