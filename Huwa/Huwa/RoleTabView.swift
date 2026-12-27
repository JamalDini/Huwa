//
//  RoleTabView.swift
//

import SwiftUI

struct RoleTabView: View {
    let role: UserRole

    static let modeKey = "showRoleTabs"
    @AppStorage(RoleTabView.modeKey) private var showRoleTabs = false

    var body: some View {
        if role == .explorer || !showRoleTabs {
            explorerTabs
        } else {
            roleTabs
        }
    }

    var explorerTabs: some View {
        TabView {
            Tab("Home", systemImage: "house") { NavigationStack { DiscoverView() } }
            Tab("Events", systemImage: "calendar") { NavigationStack { EventsView() } }
            Tab("Map", systemImage: "map") { NavigationStack { ActivityMapView() } }
            Tab("My Log", systemImage: "book") { NavigationStack { HobbyLogView() } }
            Tab("Profile", systemImage: "person") { NavigationStack { ProfileView() } }
        }
        .tabViewStyle(.sidebarAdaptable)        // iPad: the tabs can become a sidebar
    }


    @ViewBuilder
    var roleTabs: some View {
        switch role {
        case .host:
            TabView {
                Tab("Home", systemImage: "house") { NavigationStack { HostHomeView() } }
                Tab("Create", systemImage: "plus.circle") { NavigationStack { CreateEventView() } }
                Tab("Attendees", systemImage: "person.2") { NavigationStack { AttendeesView() } }
                Tab("Profile", systemImage: "person") { NavigationStack { ProfileView() } }
            }
            .tabViewStyle(.sidebarAdaptable)
        case .provider:
            TabView {
                Tab("Dashboard", systemImage: "square.grid.2x2") { NavigationStack { ProviderDashboardView() } }
                Tab("Listings", systemImage: "list.bullet") { NavigationStack { ProviderListingsView() } }
                Tab("Bookings", systemImage: "ticket") { NavigationStack { ProviderBookingsView() } }
                Tab("Reviews", systemImage: "star") { NavigationStack { ProviderReviewsView() } }
                Tab("Profile", systemImage: "person") { NavigationStack { ProfileView() } }
            }
            .tabViewStyle(.sidebarAdaptable)
        case .admin:
            TabView {
                Tab("Overview", systemImage: "square.grid.2x2") { NavigationStack { AdminOverviewView() } }
                Tab("Approvals", systemImage: "checkmark.square") { NavigationStack { ApprovalsView() } }
                Tab("Reports", systemImage: "flag") { NavigationStack { ReportsView() } }
                Tab("Users", systemImage: "person.2") { NavigationStack { UsersAdminView() } }
                Tab("Profile", systemImage: "person") { NavigationStack { ProfileView() } }
            }
            .tabViewStyle(.sidebarAdaptable)
        default:
            explorerTabs
        }
    }
}

struct PlaceholderScreen: View {
    let title: String

    var body: some View {
        NavigationStack {
            Theme.background
                .ignoresSafeArea()
                .navigationTitle(title)
        }
    }
}

#Preview("Explorer") {
    RoleTabView(role: .explorer).tint(Theme.brown).environment(AuthViewModel.preview(0))
}

#Preview("Community Host") {
    RoleTabView(role: .host).tint(Theme.brown).environment(AuthViewModel.preview(2))
}

#Preview("Activity Provider") {
    RoleTabView(role: .provider).tint(Theme.brown).environment(AuthViewModel.preview(3))
}

#Preview("Admin") {
    RoleTabView(role: .admin).tint(Theme.brown).environment(AuthViewModel.preview(4))
}
