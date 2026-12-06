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

/// A small iCloud icon that shows the sync state. A tooltip on the Mac gives the gist; a click or tap opens the
/// details in a popover.
struct SyncStatusView: View {
    @Environment(CloudSyncMonitor.self) private var monitor
    @State private var showsDetail = false

    var body: some View {
        Button {
            showsDetail = true
        } label: {
            Label(monitor.statusTitle, systemImage: monitor.statusSymbol)
                .labelStyle(.iconOnly)
                .foregroundStyle(monitor.isFailed ? AnyShapeStyle(.red) : AnyShapeStyle(.secondary))
                .symbolEffect(.pulse, isActive: monitor.state == .syncing)
        }
        .buttonStyle(.borderless)
        .help(monitor.statusDetail)
        .accessibilityHint(monitor.statusDetail)
        .popover(isPresented: $showsDetail) {
            SyncStatusDetailView()
                .presentationCompactAdaptation(.popover)
        }
    }
}
