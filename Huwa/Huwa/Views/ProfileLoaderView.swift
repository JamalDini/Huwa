//
//  ProfileLoaderView.swift
//  Huwa
//

import SwiftUI

struct ProfileLoaderView: View {
    let userId: String
    @State private var viewModel = SocialViewModel()

    var body: some View {
        Group {
            if let user = viewModel.user(id: userId) {
                PublicProfileView(user: user, viewModel: viewModel)
            } else if viewModel.users.isEmpty {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .huwaScreenBackground()
            } else {
                ContentUnavailableView("Profile not found", systemImage: "person.crop.circle.badge.questionmark")
                    .huwaScreenBackground()
            }
        }
        .onAppear {
            viewModel.startListening()
        }
    }
}

#Preview {
    NavigationStack {
        ProfileLoaderView(userId: SampleData.jamal.id)
    }
    .environment(AuthViewModel.preview(0))
}
