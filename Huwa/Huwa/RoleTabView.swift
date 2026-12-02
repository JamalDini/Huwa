//
//  RoleTabView.swift
//  Huwa
//
//  Tab bars for each role (TabBar/Explorer, Host, Provider, Admin).
//  Each tab shows.
//

import SwiftUI

struct RoleTabView: View {
    let role: UserRole

    var body: some View {
        switch role {
        case .explorer:
            TabView {
                Tab("Home", systemImage: "house") { PlaceholderScreen(title: "Home") }
                Tab("Events", systemImage: "calendar") { PlaceholderScreen(title: "Events") }
                Tab("Map", systemImage: "map") { PlaceholderScreen(title: "Map") }
                Tab("My Log", systemImage: "book") { PlaceholderScreen(title: "My Log") }
                Tab("Profile", systemImage: "person") { PlaceholderScreen(title: "Profile") }
            }
            .tabViewStyle(.sidebarAdaptable)
        case .host:
            TabView {
                Tab("Home", systemImage: "house") { PlaceholderScreen(title: "Home") }
                Tab("Create", systemImage: "plus.circle") { PlaceholderScreen(title: "Create") }
                Tab("Attendees", systemImage: "person.2") { PlaceholderScreen(title: "Attendees") }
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
                Tab("Overview", systemImage: "square.grid.2x2") { PlaceholderScreen(title: "Overview") }
                Tab("Approvals", systemImage: "checkmark.square") { PlaceholderScreen(title: "Approvals") }
                Tab("Reports", systemImage: "flag") { PlaceholderScreen(title: "Reports") }
                Tab("Users", systemImage: "person.2") { PlaceholderScreen(title: "Users") }
            }
            .tabViewStyle(.sidebarAdaptable)
        }
    }
}

/// Empty screen used as placeholder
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
