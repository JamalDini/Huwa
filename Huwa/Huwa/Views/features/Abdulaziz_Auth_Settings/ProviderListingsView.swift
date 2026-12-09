
import SwiftUI

struct ProviderListingsView: View {
    @Environment(AuthViewModel.self) private var auth
    @State var viewModel = ProviderViewModel()
    @State private var filter: ApprovalStatus?          // nil = All
    @State private var showNewListing = false

    let filters: [ApprovalStatus] = [.approved, .pending, .rejected, .paused]

    var shownActivities: [Activity] {
        viewModel.myActivities.filter { filter == nil || $0.status == filter }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Theme.spacingS) {
                        ChipView(title: "All (\(viewModel.myActivities.count))", isSelected: filter == nil) {
                            filter = nil
                        }
                        ForEach(filters, id: \.self) { status in
                            ChipView(title: label(status) + " (\(viewModel.myActivities.filter { $0.status == status }.count))", isSelected: filter == status) {
                                filter = status
                            }
                        }
                    }
                }
                if shownActivities.isEmpty {
                    ContentUnavailableView("No listings here", systemImage: "list.bullet", description: Text("Tap + to add an activity."))
                }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 320), alignment: .top)], spacing: Theme.spacingM) {
                    ForEach(shownActivities) { activity in
                        listingCard(activity)
                    }
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .navigationTitle("My Listings")
        .onAppear {
            if let id = auth.profile?.id {
                viewModel.startListening(providerId: id)
            }
        }
        .errorAlert($viewModel.errorMessage)
        .toolbar {
            Button("Add", systemImage: "plus") {
                showNewListing = true
            }
        }
        .sheet(isPresented: $showNewListing) {
            NavigationStack {
                ActivityFormView(activity: nil, viewModel: viewModel)
            }
        }
    }

    func listingCard(_ activity: Activity) -> some View {
        VStack(alignment: .leading, spacing: Theme.spacingS) {
            StatusBadge(text: label(activity.status), color: color(for: activity.status))
            Text(activity.title)
                .font(.headline)
                .foregroundStyle(Theme.ink)
            Text(detail(activity))
                .font(.footnote)
                .foregroundStyle(activity.status == .rejected ? Theme.error : Theme.ink2)

            HStack(spacing: Theme.spacingS) {
                NavigationLink(activity.status == .rejected ? "See reason & fix" : "Edit") {
                    ActivityFormView(activity: activity, viewModel: viewModel)
                }
                .buttonStyle(.huwa(.outline, fullWidth: false))
                switch activity.status {
                case .approved:
                    Button("Pause") { change(activity, to: .paused) }
                        .buttonStyle(.huwa(.outline, fullWidth: false))
                case .paused:
                    Button("Resume") { change(activity, to: .approved) }
                        .buttonStyle(.huwa(.primary, fullWidth: false))
                case .pending:
                    Button("Withdraw") { change(activity, to: .cancelled) }
                        .buttonStyle(.huwa(.outline, fullWidth: false))
                default:
                    EmptyView()
                }
            }
        }
        .huwaCard()
        .overlay(RoundedRectangle(cornerRadius: Theme.cornerRadius).stroke(Theme.line))
    }

    func detail(_ activity: Activity) -> String {
        switch activity.status {
        case .approved:
            let bookings = viewModel.myBookings.filter { $0.activityId == activity.id && $0.status != .cancelled }.count
            return "\(bookings) bookings · ★ " + (activity.reviewCount == 0 ? "New" : String(format: "%.1f", activity.rating))
        case .pending:
            return "Waiting for admin review · usually within 24 h"
        case .rejected:
            return "Admin: " + (activity.adminNote ?? "No reason given")
        case .paused:
            return "Paused · hidden from Discover"
        case .cancelled:
            return "Withdrawn"
        }
    }

    func change(_ activity: Activity, to status: ApprovalStatus) {
        do {
            try viewModel.setListingStatus(activity, to: status)
        } catch {
            viewModel.errorMessage = error.localizedDescription
        }
    }

    func label(_ status: ApprovalStatus) -> String {
        status == .approved ? "Live" : status.rawValue
    }

    func color(for status: ApprovalStatus) -> Color {
        switch status {
        case .approved: return Theme.success
        case .pending, .paused: return Theme.warning
        case .rejected, .cancelled: return Theme.error
        }
    }
}

#Preview {
    NavigationStack {
        ProviderListingsView(viewModel: .preview)
    }
    .environment(AuthViewModel.preview(3))
}
