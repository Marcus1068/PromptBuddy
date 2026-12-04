//
//  SamplePromptInstaller.swift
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

import SwiftData
import SwiftUI

/// Adds the sample prompts to a new library and merges sample copies from two devices.
/// It has no visible content; place it in the background of the main view.
struct SamplePromptInstaller: View {
    /// How long to wait for iCloud before deciding the library is empty, for example when offline.
    private static let importTimeout = Duration.seconds(15)

    @Environment(LibraryModel.self) private var library
    @Environment(CloudSyncMonitor.self) private var syncMonitor
    @Query private var prompts: [Prompt]

    var body: some View {
        Color.clear
            .accessibilityHidden(true)
            .task(id: syncMonitor.hasCompletedFirstImport) {
                // The unit test host shares the app's settings; it must not mark the samples as checked.
                guard !PersistenceController.isRunningTests else { return }
                // Wait for the prompts already in iCloud, so a second device doesn't add the samples again.
                if !syncMonitor.hasCompletedFirstImport {
                    do {
                        try await Task.sleep(for: Self.importTimeout)
                    } catch {
                        return
                    }
                }
                library.installSamplePromptsIfNeeded()
            }
            .task(id: sampleCopyCount) {
                library.removeDuplicateSamplePrompts()
            }
    }

    private var sampleCopyCount: Int {
        let sampleIDs = SamplePrompt.identifiers
        return prompts.count { $0.uuid.map(sampleIDs.contains) ?? false }
    }
}
