//
//  SyncStatusView.swift
//  PromptBuddy
//
//  Copyright (C) 2026 Marcus Deuß
//  SPDX-License-Identifier: GPL-3.0-or-later
//
//  This program is free software: you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation, either version 3 of the License, or
//  (at your option) any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with this program.  If not, see <https://www.gnu.org/licenses/>.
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
