//
//  WidgetSnapshotUpdater.swift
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

import OSLog
import SwiftData
import SwiftUI
import WidgetKit

/// Keeps the widget snapshot up to date. It has no visible content; place it in the background of the main view.
/// Changes are collected for a moment, so typing in the editor doesn't reload the widgets on every key press.
struct WidgetSnapshotUpdater: View {
    @Query(filter: Prompt.inLibrary) private var prompts: [Prompt]

    private static let logger = Logger(subsystem: "de.marcus-deuss.PromptBuddy", category: "WidgetSnapshot")

    var body: some View {
        let snapshot = WidgetSnapshotBuilder.snapshot(from: prompts)
        Color.clear
            .accessibilityHidden(true)
            .task(id: snapshot) {
                do {
                    try await Task.sleep(for: .seconds(1))
                } catch {
                    return
                }
                save(snapshot)
            }
    }

    private func save(_ snapshot: WidgetSnapshot) {
        guard snapshot != WidgetSnapshot.load() else { return }
        do {
            try snapshot.save()
            WidgetCenter.shared.reloadAllTimelines()
            ControlCenter.shared.reloadAllControls()
        } catch {
            Self.logger.error("Could not save widget snapshot: \(error.localizedDescription, privacy: .public)")
        }
    }
}
