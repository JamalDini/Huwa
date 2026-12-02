//
//  NotificationsView.swift
//  Huwa
//
//  Figma: Notifications, Notifications-Bookings, Notifications-Social
//

import SwiftUI

struct NotificationsView: View {
    @Environment(AuthViewModel.self) private var auth
    @State var viewModel = NotificationsViewModel()
    @State private var filter = "All"

    var list: [AppNotification] {
        viewModel.notifications.filter { item in
            switch filter {
            case "Bookings": return item.kind == .booking || item.kind == .reminder
            case "Social": return item.kind == .social || item.kind == .badge || item.kind == .review
            default: return true
            }
        }
    }

    var today: [AppNotification] { list.filter { Calendar.current.isDateInToday($0.date) } }
    var earlier: [AppNotification] { list.filter { !Calendar.current.isDateInToday($0.date) } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                HStack(spacing: Theme.spacingS) {
                    ForEach(["All", "Bookings", "Social"], id: \.self) { name in
                        ChipView(title: name, isSelected: filter == name) { filter = name }
                    }
                }
                if list.isEmpty {
                    ContentUnavailableView("No notifications", systemImage: "bell")
                }
                if !today.isEmpty {
                    SectionHeader(title: "Today")
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 320), alignment: .top)], spacing: Theme.spacingM) {
                        ForEach(today) { row($0) }
                    }
                }
                if !earlier.isEmpty {
                    SectionHeader(title: "Earlier")
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 320), alignment: .top)], spacing: Theme.spacingM) {
                        ForEach(earlier) { row($0) }
                    }
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            Button("Mark all read") { viewModel.markAllRead() }
        }
        .onAppear {
            if let id = auth.profile?.id {
                viewModel.startListening(userId: id)
            }
        }
        .errorAlert($viewModel.errorMessage)
    }

    func row(_ item: AppNotification) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon(item.kind))
                .foregroundStyle(Theme.brown)
                .frame(width: 40, height: 40)
                .background(Theme.sand, in: .rect(cornerRadius: Theme.smallCornerRadius))
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(.headline)
                    .foregroundStyle(Theme.ink)
                Text(item.message)
                    .font(.subheadline)
                    .foregroundStyle(Theme.ink2)
                Text(item.date.formatted(.relative(presentation: .named)))
                    .font(.caption)
                    .foregroundStyle(Theme.ink3)
            }
            Spacer()
            if !item.isRead {
                Circle()
                    .fill(Theme.caramel)
                    .frame(width: 8, height: 8)
                    .accessibilityLabel("Unread")
            }
        }
        .huwaCard(padding: 12)
    }

    func icon(_ kind: NotificationKind) -> String {
        switch kind {
        case .booking: return "ticket"
        case .reminder: return "clock"
        case .badge: return "rosette"
        case .social: return "heart"
        case .review: return "star"
        case .event: return "calendar"
        case .approval: return "checkmark.seal"
        case .report: return "flag"
        }
    }
}

#Preview {
    NavigationStack {
        NotificationsView(viewModel: .preview)
    }
    .environment(AuthViewModel.preview())
}
