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
    @State private var roleChange: (user: AppUser, role: UserRole)?
    @State private var userForPoints: AppUser?
    @State private var superViewModel = SuperAdminViewModel()

    // Only the super admin sees "Change role" and can suspend admins.
    var isSuper: Bool { auth.profile?.isSuper == true }

    func canSuspend(_ user: AppUser) -> Bool {
        !user.isSuper && user.id != auth.profile?.id && (user.role != .admin || isSuper)
    }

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
                Label(isSuper ? "You're the super admin: use Manage on any account to change the role (add an admin), verify, or adjust points."
                              : "Roles come from the sign-in email, or from an approved role application.",
                      systemImage: isSuper ? "crown" : "info.circle")
                    .font(.caption)
                    .foregroundStyle(Theme.ink2)

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 320), alignment: .top)], spacing: Theme.spacingM) {
                    ForEach(list) { user in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 12) {
                                // Tap the person to open their profile
                                NavigationLink {
                                    ProfileLoaderView(userId: user.id)
                                } label: {
                                    HStack(spacing: 12) {
                                        AvatarView(initials: String(user.firstName.prefix(1) + user.lastName.prefix(1)), size: 40)
                                        VStack(alignment: .leading, spacing: 4) {
                                            HStack(spacing: 4) {
                                                Text(user.firstName + " " + user.lastName)
                                                    .font(.headline)
                                                    .foregroundStyle(Theme.ink)
                                                    .lineLimit(1)
                                                if user.isVerified == true {
                                                    Image(systemName: "checkmark.seal.fill")
                                                        .foregroundStyle(Theme.brown)
                                                        .accessibilityLabel("Verified")
                                                }
                                            }
                                            Text(user.email)
                                                .font(.caption)
                                                .foregroundStyle(Theme.ink2)
                                                .lineLimit(1)
                                            StatusBadge(text: user.isSuspended ? "Suspended" : (user.isSuper ? "Super Admin" : user.role.rawValue), color: user.isSuspended ? Theme.error : Theme.brown)
                                        }
                                    }
                                }
                                .buttonStyle(.plain)
                                Spacer(minLength: 8)
                                if canSuspend(user) {
                                    Button(user.isSuspended ? "Restore" : "Suspend") {
                                        if user.isSuspended {
                                            toggleSuspend(user)
                                        } else {
                                            userToSuspend = user
                                        }
                                    }
                                    .buttonStyle(.huwa(user.isSuspended ? .outline : .destructive, fullWidth: false))
                                }
                            }
                            // Super admin only role (this is how a new admin is added), verified, points
                            if isSuper && !user.isSuper && user.id != auth.profile?.id {
                                Menu {
                                    Menu("Change role") {
                                        ForEach(UserRole.allCases, id: \.self) { item in
                                            if item == user.role {
                                                Label(item.rawValue + " (now)", systemImage: "checkmark")
                                            } else {
                                                Button(item.rawValue) {
                                                    roleChange = (user, item)
                                                }
                                            }
                                        }
                                    }
                                    if user.role == .host || user.role == .provider {
                                        Button(user.isVerified == true ? "Remove verified" : "Mark as verified ✓",
                                               systemImage: "checkmark.seal") {
                                            setVerified(user, user.isVerified != true)
                                        }
                                    }
                                    Button("Adjust points", systemImage: "star.circle") {
                                        userForPoints = user
                                    }
                                } label: {
                                    Label("Manage", systemImage: "slider.horizontal.3")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(Theme.brown)
                                }
                                .padding(.leading, 52)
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
        .sheet(item: $userForPoints) { user in
            AdjustPointsView(user: user)
        }
        .alert(roleChange.map { "Make " + $0.user.firstName + " a " + $0.role.rawValue + "?" } ?? "",
               isPresented: Binding(get: { roleChange != nil }, set: { if !$0 { roleChange = nil } })) {
            Button("Change role") {
                if let change = roleChange {
                    setRole(change.user, change.role)
                }
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            if roleChange?.role == .admin {
                Text("They will be able to approve, remove content and suspend users.")
            } else {
                Text("Their tabs and tools will change to the new role.")
            }
        }
    }

    func setVerified(_ user: AppUser, _ verified: Bool) {
        guard let admin = auth.profile else { return }
        do {
            try superViewModel.setVerified(user, verified, admin: admin)
        } catch {
            viewModel.errorMessage = error.localizedDescription
        }
    }

    func setRole(_ user: AppUser, _ role: UserRole) {
        guard let admin = auth.profile else { return }
        do {
            try viewModel.setRole(user, to: role, admin: admin)
        } catch {
            viewModel.errorMessage = error.localizedDescription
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

