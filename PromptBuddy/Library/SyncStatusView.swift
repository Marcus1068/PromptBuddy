//
//  SyncStatusView.swift
//  PromptBuddy
//

import SwiftUI

/// A small iCloud icon that shows the sync state. Details appear as a tooltip on the Mac and, since iPhone and iPad
/// have no tooltips, in a popover when the icon is clicked or tapped.
struct SyncStatusView: View {
    @Environment(CloudSyncMonitor.self) private var monitor
    @State private var showsDetail = false

    var body: some View {
        Button {
            showsDetail = true
        } label: {
            Label(title, systemImage: symbol)
                .labelStyle(.iconOnly)
                .foregroundStyle(isError ? AnyShapeStyle(.red) : AnyShapeStyle(.secondary))
                .symbolEffect(.pulse, isActive: monitor.state == .syncing)
        }
        .buttonStyle(.borderless)
        .help(detail)
        .accessibilityHint(detail)
        .popover(isPresented: $showsDetail) {
            Text(detail)
                .fixedSize(horizontal: false, vertical: true)
                .frame(idealWidth: 280)
                .padding()
                .presentationCompactAdaptation(.popover)
        }
    }

    private var isError: Bool {
        if case .failed = monitor.state { return true }
        return false
    }

    private var symbol: String {
        switch monitor.state {
        case .localOnly: "icloud.slash"
        case .waiting, .syncing: "arrow.triangle.2.circlepath.icloud"
        case .synced: "checkmark.icloud"
        case .failed: "exclamationmark.icloud"
        }
    }

    private var title: String {
        switch monitor.state {
        case .localOnly: String(localized: "Nur lokal gespeichert")
        case .waiting: String(localized: "iCloud verbindet …")
        case .syncing: String(localized: "iCloud synchronisiert …")
        case .synced: String(localized: "Mit iCloud synchronisiert")
        case .failed: String(localized: "iCloud-Fehler")
        }
    }

    private var detail: String {
        switch monitor.state {
        case .synced(let date):
            String(localized: "Mit iCloud synchronisiert, zuletzt \(date.formatted(date: .omitted, time: .shortened))")
        case .failed(let message):
            String(localized: "iCloud-Fehler: \(message)")
        case .localOnly:
            String(localized: "CloudKit ist nicht aktiv. Ist die App mit einem Team signiert?")
        default:
            title
        }
    }
}
