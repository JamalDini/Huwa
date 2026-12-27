//
//  RoleTabView.swift
//

import SwiftUI

struct RoleTabView: View {
    let role: UserRole

    var body: some View {
        switch role {
        case .explorer:
            TabView {
                Tab("Home", systemImage: "house") { NavigationStack {DiscoverView()} }
                Tab("Events", systemImage: "calendar") { PlaceholderScreen(title: "Events") }
                Tab("Map", systemImage: "map") { NavigationStack{ActivityMapView()} }
                Tab("My Log", systemImage: "book") { PlaceholderScreen(title: "My Log") }
                Tab("Profile", systemImage: "person") { NavigationStack{ProfileView()}}
            }
            .tabViewStyle(.sidebarAdaptable)
        case .host:
            TabView {
                Tab("Home", systemImage: "house") { NavigationStack { HostHomeView() } }
                Tab("Create", systemImage: "plus.circle") { NavigationStack { CreateEventView() } }
                Tab("Attendees", systemImage: "person.2") { NavigationStack { AttendeesView() } } 
            }
            .tabViewStyle(.sidebarAdaptable)
        case .provider:
            TabView {
                Tab("Dashboard", systemImage: "square.grid.2x2") { PlaceholderScreen(title: "Dashboard") }
                Tab("Listings", systemImage: "list.bullet") { PlaceholderScreen(title: "Listings") }
                Tab("Bookings", systemImage: "ticket") { PlaceholderScreen(title: "Bookings") }
                Tab("Reviews", systemImage: "star") { PlaceholderScreen(title: "Reviews") }
            }
            .tabViewStyle(.sidebarAdaptable)
        case .admin:
            TabView {
                Tab("Overview", systemImage: "square.grid.2x2") { NavigationStack { AdminOverviewView() } }
                Tab("Approvals", systemImage: "checkmark.square") { NavigationStack { ApprovalsView() } }
                Tab("Reports", systemImage: "flag") { NavigationStack { ReportsView() } }
                Tab("Users", systemImage: "person.2") { NavigationStack { UsersAdminView() } }
            }
            .tabViewStyle(.sidebarAdaptable)
        }
    }
}

// Empty screen used as placeholder
struct PlaceholderScreen: View {
    let title: String

    var body: some View {
        NavigationStack{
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
