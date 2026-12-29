//
//  ProviderDashboardView.swift
//

import SwiftUI
import Charts

struct ProviderDashboardView: View {
    @Environment(AuthViewModel.self) private var auth
    @State var viewModel = ProviderViewModel()
    @State private var showNewListing = false
    @State private var errorMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                if let user = auth.profile {
                    header(user)
                }

                Button {
                    showNewListing = true
                } label: {
                    Label("New listing", systemImage: "plus")
                }
                .buttonStyle(.huwa(.primary))

                if !viewModel.attentionItems.isEmpty {
                    attentionCard
                }

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 150))], spacing: 12) {
                    statTile("ticket", "\(viewModel.bookingsThisMonth.count)", "Bookings this month")
                    statTile("tag", viewModel.revenueThisMonth.bhdText, "Revenue (" + Date().formatted(.dateTime.month(.abbreviated)) + ")")
                    statTile("star", viewModel.averageRating == 0 ? "New" : String(format: "%.1f ★", viewModel.averageRating), "Average rating")
                    statTile("list.bullet", "\(viewModel.myActivities.filter { $0.status == .approved }.count)", "Live listings")
                }

                VStack(alignment: .leading, spacing: Theme.spacingS) {
                    Text("Bookings per week")
                        .font(.headline)
                    Text("Last 6 weeks")
                        .font(.caption)
                        .foregroundStyle(Theme.ink2)
                    Chart(viewModel.bookingsPerWeek, id: \.week) { item in
                        BarMark(x: .value("Week", item.week), y: .value("Bookings", item.count))
                            .foregroundStyle(Theme.caramel)
                            .cornerRadius(6)
                    }
                    .frame(height: 140)
                }
                .huwaCard()

                SectionHeader(title: "Upcoming bookings")
                if viewModel.upcomingBookings.isEmpty {
                    Text("No upcoming bookings yet.")
                        .foregroundStyle(Theme.ink2)
                }
                ForEach(viewModel.upcomingBookings.prefix(3)) { booking in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(booking.date.shortDateTimeText)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Theme.caramel)
                        Text(booking.activityTitle)
                            .font(.headline)
                            .foregroundStyle(Theme.ink)
                        Text(booking.userName + " · \(booking.participants) " + (booking.participants == 1 ? "person" : "people"))
                            .font(.footnote)
                            .foregroundStyle(Theme.ink2)
                    }
                    .huwaCard()
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .onAppear {
            if let id = auth.profile?.id {
                viewModel.startListening(providerId: id)
            }
        }
        .errorAlert($viewModel.errorMessage)
        .errorAlert($errorMessage)
        .sheet(isPresented: $showNewListing) {
            NavigationStack {
                ActivityFormView(activity: nil, viewModel: viewModel)
            }
        }
    }


    func header(_ user: AppUser) -> some View {
        HStack(alignment: .center, spacing: 14) {
            AvatarView(initials: String(user.firstName.prefix(1) + user.lastName.prefix(1)), size: 56)
            VStack(alignment: .leading, spacing: 6) {
                Text("Hi, " + user.firstName)
                    .font(.title2.bold())
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                if let business = user.businessName {
                    Text(business)
                        .font(.subheadline)
                        .foregroundStyle(Theme.ink2)
                }
                StatusBadge(text: user.role.rawValue, color: .white, background: Theme.brown)
                    .padding(.top, 2)
            }
            Spacer(minLength: 8)
            IconCircleButton(systemImage: "rectangle.portrait.and.arrow.right", label: "Log out") {
                do {
                    try auth.signOut()
                } catch {
                    errorMessage = error.localizedDescription
                }
            }
        }
        .padding(.bottom, Theme.spacingS)
    }

    var attentionCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("NEEDS YOUR ATTENTION")
                .font(.caption.weight(.bold))
                .foregroundStyle(Theme.warning)
                .padding([.horizontal, .top])
                .padding(.bottom, 8)
            ForEach(viewModel.attentionItems, id: \.self) { item in
                Divider()
                Label(item, systemImage: "exclamationmark.circle")
                    .font(.subheadline)
                    .foregroundStyle(Theme.ink)
                    .padding()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.warningBackground, in: .rect(cornerRadius: Theme.cornerRadius))
        .overlay(RoundedRectangle(cornerRadius: Theme.cornerRadius).stroke(Theme.warning.opacity(0.5)))
    }

    func statTile(_ icon: String, _ value: String, _ title: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon)
                .foregroundStyle(Theme.brown)
                .frame(width: 32, height: 32)
                .background(Theme.sand, in: .rect(cornerRadius: 8))
            Text(value)
                .font(.title2.bold())
                .foregroundStyle(Theme.ink)
            Text(title)
                .font(.caption)
                .foregroundStyle(Theme.ink2)
        }
        .huwaCard()
    }
}

#Preview {
    NavigationStack {
        ProviderDashboardView(viewModel: .preview)
    }
    .environment(AuthViewModel.preview(3))
}
