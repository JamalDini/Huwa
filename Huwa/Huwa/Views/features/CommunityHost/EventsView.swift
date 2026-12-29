//
//  EventsView.swift
//

import SwiftUI

struct EventsView: View {
    @Environment(AuthViewModel.self) private var auth
    @State var viewModel = EventsViewModel()
    @State private var category: String?
    @State private var selectedDay: Date?
    @State private var onlyFree = false
    @State private var onlyGoing = false     

    var week: [Date] {
        (0..<7).map { Calendar.current.startOfDay(for: Date()).addingTimeInterval(Double($0) * 86_400) }
    }

    var shown: [CommunityEvent] {
        viewModel.upcoming.filter { event in
            (category == nil || event.category == category) &&
            (!onlyFree || event.ticketPrice == 0) &&
            (!onlyGoing || event.attendeeIds.contains(auth.profile?.id ?? "")) &&
            (selectedDay == nil || Calendar.current.isDate(event.date, inSameDayAs: selectedDay!))
        }
    }

    var days: [(day: Date, events: [CommunityEvent])] {
        Dictionary(grouping: shown) { Calendar.current.startOfDay(for: $0.date) }
            .map { (day: $0.key, events: $0.value.sorted { $0.date < $1.date }) }
            .sorted { $0.day < $1.day }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                Text("Events")
                    .font(.largeTitle.bold())
                    .foregroundStyle(Theme.ink)

                weekStrip

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Theme.spacingS) {
                        ChipView(title: "All", isSelected: category == nil && !onlyFree && !onlyGoing) {
                            category = nil
                            onlyFree = false
                            onlyGoing = false
                        }
                        ChipView(title: "Going", systemImage: "ticket", isSelected: onlyGoing) { onlyGoing.toggle() }
                        ChipView(title: "Free", isSelected: onlyFree) { onlyFree.toggle() }
                        ForEach(Category.all) { item in
                            ChipView(title: item.name, systemImage: item.symbol, isSelected: category == item.name) {
                                category = item.name
                            }
                        }
                    }
                }

                if shown.isEmpty {
                    ContentUnavailableView("No upcoming events", systemImage: "calendar")
                }
                ForEach(days, id: \.day) { group in
                    Text(group.day.formatted(.dateTime.weekday(.wide).day().month(.wide)).uppercased())
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.ink2)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 320), alignment: .top)], spacing: Theme.spacingM) {
                        ForEach(group.events) { event in
                            NavigationLink {
                                EventDetailsView(event: event, viewModel: viewModel)
                            } label: {
                                eventCard(event)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { viewModel.startListening() }
        .errorAlert($viewModel.errorMessage)
    }

    var weekStrip: some View {
        HStack(spacing: 4) {
            ForEach(week, id: \.self) { day in
                let isSelected = selectedDay == day
                let count = viewModel.upcoming.filter { Calendar.current.isDate($0.date, inSameDayAs: day) }.count
                Button {
                    selectedDay = isSelected ? nil : day
                } label: {
                    VStack(spacing: 4) {
                        Text(day.formatted(.dateTime.weekday(.abbreviated)))
                            .font(.caption2)
                        Text(day.formatted(.dateTime.day()))
                            .font(.headline)
                        Circle()
                            .fill(count > 0 ? (isSelected ? Color.white : Theme.caramel) : Color.clear)
                            .frame(width: 5, height: 5)
                    }
                    .foregroundStyle(isSelected ? .white : Theme.ink)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(isSelected ? Theme.brown : Color.clear, in: .rect(cornerRadius: 12))
                }
                .buttonStyle(.plain)
            }
        }
        .huwaCard(padding: 8)
    }

    func eventCard(_ event: CommunityEvent) -> some View {
        let spotsLeft = max(0, event.capacity - event.attendeeIds.count)
        return VStack(alignment: .leading, spacing: 0) {
            RemoteImage(urlString: event.imageURL, symbol: event.symbol, height: 140)
                .overlay(alignment: .topLeading) {
                    DateBox(date: event.date)
                        .padding(12)
                }
                .overlay(alignment: .topTrailing) {
                    StatusBadge(text: event.ticketPrice == 0 ? "Free" : event.ticketPrice.bhdText, color: Theme.ink, background: .white)
                        .padding(12)
                }
            VStack(alignment: .leading, spacing: 4) {
                Text(event.title)
                    .font(.headline)
                    .foregroundStyle(Theme.ink)
                Label(event.locationName, systemImage: "mappin")
                    .font(.footnote)
                    .foregroundStyle(Theme.ink2)
                Label("Hosted by " + event.hostName, systemImage: "person")
                    .font(.footnote)
                    .foregroundStyle(Theme.ink2)
                HStack {
                    Text("\(event.attendeeIds.count) going")
                        .font(.footnote.weight(.semibold))
                    Spacer()
                    StatusBadge(text: spotsLeft == 0 ? "Full" : "\(spotsLeft) spots left", color: spotsLeft == 0 ? Theme.error : Theme.warning)
                }
            }
            .padding(14)
        }
        .background(Theme.card)
        .clipShape(.rect(cornerRadius: Theme.largeCornerRadius))
        .overlay(RoundedRectangle(cornerRadius: Theme.largeCornerRadius).strokeBorder(Theme.line))
    }
}

#Preview {
    NavigationStack {
        EventsView(viewModel: .preview)
    }
    .environment(AuthViewModel.preview(0))
}
