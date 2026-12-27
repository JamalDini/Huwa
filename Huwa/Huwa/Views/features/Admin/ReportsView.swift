//
//  ReportsView.swift
//

import SwiftUI

struct ReportsView: View {
    @Environment(AuthViewModel.self) private var auth
    @State var viewModel = AdminViewModel()

    var openReports: [Report] {
        viewModel.openReports
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spacingM) {
                Text("\(openReports.count) open")
                    .font(.subheadline)
                    .foregroundStyle(Theme.ink2)
                if openReports.isEmpty {
                    ContentUnavailableView("No open reports", systemImage: "checkmark.shield")
                }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 320), alignment: .top)], spacing: Theme.spacingM) {
                    ForEach(openReports) { report in
                        VStack(alignment: .leading, spacing: Theme.spacingS) {
                            HStack {
                                StatusBadge(text: report.targetType.rawValue, color: Theme.ink, background: Theme.sand)
                                StatusBadge(text: report.reason, color: Theme.error, background: Theme.errorBackground)
                            }
                            Text(report.targetTitle)
                                .font(.headline)
                                .foregroundStyle(Theme.ink)
                            if !report.details.isEmpty {
                                Text(report.details)
                                    .font(.subheadline)
                                    .foregroundStyle(Theme.ink2)
                            }
                            HStack(spacing: Theme.spacingS) {
                                Button("Dismiss") { close(report, as: .dismissed) }
                                    .buttonStyle(.huwa(.outline))
                                Button("Remove " + report.targetType.rawValue.lowercased()) { removeContent(report) }
                                    .buttonStyle(.huwa(.destructive))
                            }
                        }
                        .huwaCard()
                        .overlay(RoundedRectangle(cornerRadius: Theme.cornerRadius).stroke(Theme.line))
                    }
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .huwaScreenBackground()
        .navigationTitle("Reports")
        .onAppear { viewModel.startListening() }
        .errorAlert($viewModel.errorMessage)
    }

    func removeContent(_ report: Report) {
        guard let admin = auth.profile else { return }
        Task {
            do {
                try await viewModel.removeContent(of: report, admin: admin)
            } catch {
                viewModel.errorMessage = error.localizedDescription
            }
        }
    }

    func close(_ report: Report, as status: ReportStatus) {
        guard let admin = auth.profile else { return }
        do {
            try viewModel.close(report, as: status, admin: admin)
        } catch {
            viewModel.errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    NavigationStack {
        ReportsView(viewModel: .preview)
    }
    .environment(AuthViewModel.preview(4))
}
