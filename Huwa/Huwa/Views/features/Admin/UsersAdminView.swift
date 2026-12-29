//
//  UsersAdminView.swift
//

import SwiftUI

struct UsersAdminView: View {
    @Environment(AuthViewModel.self) private var auth
    @State var viewModel = AdminViewModel()
    @State private var searchText = ""
    @State private var role: UserRole?

    @State private var onlySuspended = false
    @State private var userToSuspend: AppUser?

    var list: [AppUser] {
        viewModel.users.filter { user in
            (role == nil || user.role == role) &&
            (!onlySuspended || user.isSuspended) &&
            (searchText.isEmpty || (user.firstName + " " + user.lastName + " " + user.email).localizedCaseInsensitiveContains(searchText))
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                SearchBar(text: $searchText, prompt: "Search by name or email")
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Theme.spacingS) {
                        ChipView(title: "All", isSelected: role == nil && !onlySuspended) {
                            role = nil
                            onlySuspended = false
                        }
                        ForEach(UserRole.allCases, id: \.self) { item in
                            ChipView(title: item.rawValue, isSelected: role == item) {
                                role = item
                                onlySuspended = false
                            }
                        }
                        ChipView(title: "Suspended", isSelected: onlySuspended) {
                            role = nil
                            onlySuspended = true
                        }
                    }
                }
                Label("Everyone starts as Explorer. A role changes only when you approve an application.", systemImage: "info.circle")
                    .font(.caption)
                    .foregroundStyle(Theme.ink2)

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 320), alignment: .top)], spacing: Theme.spacingM) {
                    ForEach(list) { user in
                        HStack(spacing: 12) {
                            NavigationLink {
                                ProfileLoaderView(userId: user.id)
                            } label: {
                            HStack(spacing: 12) {
                            AvatarView(initials: String(user.firstName.prefix(1) + user.lastName.prefix(1)), size: 40)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(user.firstName + " " + user.lastName)
                                    .font(.headline)
                                    .foregroundStyle(Theme.ink)
                                    .lineLimit(1)
                                Text(user.email)
                                    .font(.caption)
                                    .foregroundStyle(Theme.ink2)
                                    .lineLimit(1)
                                StatusBadge(text: user.isSuspended ? "Suspended" : user.role.rawValue, color: user.isSuspended ? Theme.error : Theme.brown)
                            }
                            }
                            }
                            .buttonStyle(.plain)
                            Spacer(minLength: 8)
                            if user.role != .admin {
                                Button(user.isSuspended ? "Restore" : "Suspend") {
                                    if user.isSuspended {
                                        toggleSuspend(user)
                                    } else {
                                        userToSuspend = user
                                    }
                                }
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(user.isSuspended ? Theme.brown : Theme.error)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .overlay(Capsule().strokeBorder(user.isSuspended ? Theme.brown : Theme.error))
                                .contentShape(Capsule())
                                .fixedSize()
                            }
                        }
                        .huwaCard(padding: 12)
                    }
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .navigationTitle("Users")
        .onAppear { viewModel.startListening() }
        .errorAlert($viewModel.errorMessage)
        .confirmationDialog("Suspend this account?", isPresented: Binding(get: { userToSuspend != nil }, set: { if !$0 { userToSuspend = nil } }), titleVisibility: .visible) {
            Button("Suspend account", role: .destructive) {
                if let user = userToSuspend {
                    toggleSuspend(user)
                }
            }
        } message: {
            Text("They can't log in, book or post until you restore the account.")
        }
    }

    func toggleSuspend(_ user: AppUser) {
        guard let admin = auth.profile else { return }
        do {
            try viewModel.toggleSuspend(user, admin: admin)
        } catch {
            viewModel.errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    NavigationStack {
        UsersAdminView(viewModel: .preview)
    }
    .environment(AuthViewModel.preview(4))
}
