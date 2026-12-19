//
//  AdminOverviewView.swift
//

import SwiftUI

struct AdminOverviewView: View {
    @Environment(AuthViewModel.self) private var auth
    @State var viewModel = AdminViewModel()
    @State private var errorMessage: String?

    var pendingCount: Int {
        viewModel.pendingActivities.count + viewModel.pendingEvents.count + viewModel.pendingApplications.count
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                if let user = auth.profile {
                    header(user)
                }

                #if DEBUG
                // Developers only: put my sample data in Firestore once
                Button("Upload samples", systemImage: "icloud.and.arrow.up") {
                    do {
                        try SampleData.uploadSocial()
                    } catch {
                        viewModel.errorMessage = error.localizedDescription
                    }
                }
                .font(.footnote)
                #endif

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 150))], spacing: 12) {
                    statTile("checkmark.square", "\(pendingCount)", "Pending approvals")
                    statTile("flag", "\(viewModel.openReports.count)", "Open reports")
                    statTile("person.2", "\(viewModel.users.count)", "Users")
                    statTile("person.badge.plus", "\(viewModel.pendingApplications.count)", "Role applications")
                }

                Text("MODERATION")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.ink2)
                VStack(spacing: 0) {
                    row("checkmark.square", "Review listings & events", count: viewModel.pendingActivities.count + viewModel.pendingEvents.count) { ApprovalsView(viewModel: viewModel) }
                    Divider()
                    row("person.badge.plus", "Role applications", subtitle: "Host / provider requests", count: viewModel.pendingApplications.count) { ApprovalsView(viewModel: viewModel) }
                    Divider()
                    row("flag", "Reported content", count: viewModel.openReports.count) { ContentUnavailableView("Coming soon", systemImage: "hammer") }   // Task 4: ReportsView(viewModel: viewModel)
                    Divider()
                    row("person.2", "Manage users") { ContentUnavailableView("Coming soon", systemImage: "hammer") }   // Task 4: UsersAdminView(viewModel: viewModel)
                }
                .huwaCard(padding: 0)

                SectionHeader(title: "Recent activity")
                if viewModel.adminLog.isEmpty {
                    Text("No admin actions yet.")
                        .foregroundStyle(Theme.ink2)
                }
                ForEach(viewModel.adminLog.prefix(5)) { action in
                    HStack(spacing: 12) {
                        Image(systemName: "clock.arrow.circlepath")
                            .foregroundStyle(Theme.brown)
                            .frame(width: 36, height: 36)
                            .background(Theme.sand, in: .rect(cornerRadius: Theme.smallCornerRadius))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(action.adminName + ": " + action.text)
                                .font(.subheadline)
                                .foregroundStyle(Theme.ink)
                            Text(action.date.formatted(.relative(presentation: .named)))
                                .font(.caption)
                                .foregroundStyle(Theme.ink3)
                        }
                    }
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .onAppear { viewModel.startListening() }
        .errorAlert($viewModel.errorMessage)
        .errorAlert($errorMessage)
    }


    func header(_ user: AppUser) -> some View {
        HStack(spacing: 12) {
            NavigationLink {
                ContentUnavailableView("Coming soon", systemImage: "hammer")   // Abdulaziz: ProfileView()
            } label: {
                AvatarView(initials: String(user.firstName.prefix(1) + user.lastName.prefix(1)), size: 52)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("Hi, " + user.firstName)
                    .font(.title2.bold())
                    .foregroundStyle(Theme.ink)
                Text("Huwa Admin team")
                    .font(.footnote)
                    .foregroundStyle(Theme.ink2)
                StatusBadge(text: "Admin", color: .white, background: Theme.brown)
            }
            Spacer()
            IconCircleButton(systemImage: "rectangle.portrait.and.arrow.right", label: "Log out") {
                do {
                    try auth.signOut()
                } catch {
                    errorMessage = error.localizedDescription
                }
            }
        }
    }

    func statTile(_ icon: String, _ value: String, _ title: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon)
                .foregroundStyle(Theme.brown)
                .frame(width: 32, height: 32)
                .background(Theme.sand, in: .rect(cornerRadius: 8))
            Text(value)
                .font(.title.bold())
                .foregroundStyle(Theme.ink)
            Text(title)
                .font(.caption)
                .foregroundStyle(Theme.ink2)
        }
        .huwaCard()
    }

    func row<Destination: View>(_ icon: String, _ title: String, subtitle: String? = nil, count: Int = 0, @ViewBuilder destination: () -> Destination) -> some View {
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
                if count > 0 {
                    StatusBadge(text: "\(count)", color: Theme.warning)
                }
                Image(systemName: "chevron.right")
                    .font(.footnote)
                    .foregroundStyle(Theme.ink3)
            }
            .padding()
        }
    }
}

#Preview {
    NavigationStack {
        AdminOverviewView(viewModel: .preview)
    }
    .environment(AuthViewModel.preview(4))
}
