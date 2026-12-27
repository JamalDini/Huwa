
import SwiftUI

struct ProfileView: View {
    @Environment(AuthViewModel.self) private var auth
    @State var viewModel = AccountViewModel()
    @State private var isConfirmingLogout = false
    @State private var errorMessage: String?
    @AppStorage(RoleTabView.modeKey) private var showRoleTabs = false

    var body: some View {
        if let user = auth.profile {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.spacingM) {
                    header(user)
                    statsCard(user)

                    HStack(spacing: Theme.spacingS) {
                        NavigationLink {
                            EditProfileView()
                        } label: {
                            Label("Edit profile", systemImage: "pencil")
                        }
                        .buttonStyle(.huwa(.secondary))
                        ShareLink(item: "Find me on Huwa: " + user.firstName + " " + user.lastName) {
                            Label("Share profile", systemImage: "square.and.arrow.up")
                        }
                        .buttonStyle(.huwa(.secondary))
                    }

                    if !user.interests.isEmpty {
                        SectionHeader(title: "Interests")
                        FlowChips(items: user.interests)
                    }

                    sectionLabel("Activity")
                    VStack(spacing: 0) {
                        row("ticket", "My bookings") { MyBookingsView() }
                        Divider()
                        row("person.2", "Friends feed") { FeedView() }
                        Divider()
                        row("bell", "Notifications") { NotificationsView() }
                        Divider()
                        row("rosette", "Achievements & rank") { AchievementsView() }
                        Divider()
                        row("heart", "Saved activities") { SavedActivitiesView() }
                    }
                    .huwaCard(padding: 0)

                    // Hosts, providers and admins are normal users too.
                    // This button switches the tab bar between the explorer tabs and their role tabs.
                    if user.role != .explorer {
                        sectionLabel("View mode")
                        Button {
                            showRoleTabs.toggle()
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "arrow.left.arrow.right")
                                    .foregroundStyle(Theme.brown)
                                    .frame(width: 34, height: 34)
                                    .background(Theme.sand, in: .rect(cornerRadius: 8))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(showRoleTabs ? "Switch to Explorer view" : "Switch to " + user.role.rawValue + " view")
                                        .foregroundStyle(Theme.ink)
                                    Text(showRoleTabs ? "Discover, book and log experiences" : "Open your " + user.role.rawValue.lowercased() + " tools")
                                        .font(.footnote)
                                        .foregroundStyle(Theme.ink2)
                                }
                                Spacer()
                            }
                            .padding()
                        }
                        .buttonStyle(.plain)
                        .huwaCard(padding: 0)
                    }

                    sectionLabel("Account")
                    VStack(spacing: 0) {
                        row("lock", "Privacy & sharing") { EditProfileView() }
                        Divider()
                        row("creditcard", "Payment methods", subtitle: "Your saved cards") { MyCardsView() }
                        if user.role == .explorer {
                            Divider()
                            row("person.badge.plus", "Become a host or provider", subtitle: "Apply to list activities or host events") { RoleRequestView() }
                        }
                        Divider()
                        Button {
                            isConfirmingLogout = true
                        } label: {
                            Label("Log out", systemImage: "rectangle.portrait.and.arrow.right")
                                .foregroundStyle(Theme.error)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding()
                        }
                    }
                    .huwaCard(padding: 0)
                }
                .padding()
                .frame(maxWidth: 700)
                .frame(maxWidth: .infinity)
            }
            .huwaScreenBackground()
            .navigationTitle("Profile")
            .errorAlert($errorMessage)
            .task {
                await viewModel.loadStats(userId: user.id)
            }
            .confirmationDialog("Log out of Huwa?", isPresented: $isConfirmingLogout, titleVisibility: .visible) {
                Button("Log out", role: .destructive) {
                    do {
                        try auth.signOut()        // RootView returns to LoginView
                    } catch {
                        errorMessage = error.localizedDescription
                    }
                }
            }
        }
    }

    func header(_ user: AppUser) -> some View {
        HStack(spacing: Theme.spacingM) {
            if let photoURL = user.photoURL {
                RemoteImage(urlString: photoURL, symbol: "person", height: 84)
                    .frame(width: 84, height: 84)
                    .clipShape(.circle)
            } else {
                AvatarView(initials: String(user.firstName.prefix(1) + user.lastName.prefix(1)), size: 84)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(user.businessName ?? user.firstName + " " + user.lastName)
                    .font(.title2.bold())
                    .foregroundStyle(Theme.ink)
                Text(user.homeArea)
                    .font(.subheadline)
                    .foregroundStyle(Theme.ink2)
                StatusBadge(text: "\(user.points) pts", color: .white, background: Theme.brown)
            }
        }
    }

    func statsCard(_ user: AppUser) -> some View {
        HStack {
            stat(viewModel.experienceCount, "Experiences")
            stat(viewModel.badgeCount, "Badges")
            stat(viewModel.followerCount, "Followers")
            stat(user.followingIds.count, "Following")
        }
        .huwaCard()
    }

    func stat(_ value: Int, _ title: String) -> some View {
        VStack(spacing: 2) {
            Text("\(value)")
                .font(.title3.bold())
                .foregroundStyle(Theme.ink)
            Text(title)
                .font(.caption)
                .foregroundStyle(Theme.ink2)
        }
        .frame(maxWidth: .infinity)
    }

    func sectionLabel(_ text: String) -> some View {
        Text(text.uppercased())
            .font(.caption.weight(.semibold))
            .foregroundStyle(Theme.ink2)
    }

    func row<Destination: View>(_ icon: String, _ title: String, subtitle: String? = nil, @ViewBuilder destination: () -> Destination) -> some View {
        NavigationLink(destination: destination()) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundStyle(Theme.brown)
                    .frame(width: 36, height: 36)
                    .background(Theme.sand, in: .rect(cornerRadius: Theme.smallCornerRadius))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .foregroundStyle(Theme.ink)
                    if let subtitle {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundStyle(Theme.ink2)
                    }
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.footnote)
                    .foregroundStyle(Theme.ink3)
            }
            .padding()
        }
    }
}
struct FlowChips: View {
    let items: [String]

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), alignment: .leading)], alignment: .leading, spacing: 8) {
            ForEach(items, id: \.self) { item in
                ChipView(title: item, systemImage: Category.all.first { $0.name == item }?.symbol)
            }
        }
    }
}

#Preview {
    NavigationStack {
        ProfileView(viewModel: .preview)
    }
    .environment(AuthViewModel.preview(0))
}
