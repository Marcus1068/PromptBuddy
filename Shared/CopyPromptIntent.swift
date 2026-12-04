//
//  CopyPromptIntent.swift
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

import AppIntents
import OSLog
import WidgetKit

/// Copies a prompt from a widget. Reads the text from the widget snapshot, so it works without the app running.
struct CopyPromptIntent: AppIntent {
    static let title: LocalizedStringResource = "Prompt kopieren"
    /// Only for widget buttons. Shortcuts get their own action with a prompt picker.
    static let isDiscoverable = false

    private static let logger = Logger(subsystem: "de.marcus-deuss.PromptBuddy", category: "CopyPromptIntent")

    @Parameter(title: "Prompt-ID")
    var promptID: String

    init() {}

    init(promptID: String) {
        self.promptID = promptID
    }

    func perform() async throws -> some IntentResult {
        guard let item = WidgetSnapshot.load()?.items.first(where: { $0.id == promptID }) else {
            Self.logger.error("Prompt for widget copy not found.")
            return .result()
        }
        if item.hasPlaceholders {
            // Widgets and controls can't ask for placeholder values, so the app takes over with its fill-in sheet.
            return .result(opensIntent: FillPromptIntent(promptID: promptID))
        }
        await PasteboardWriter.copy(item.content)
        Self.logger.info("Copied prompt from widget in \(ProcessInfo.processInfo.processName, privacy: .public).")
        CopyConfirmation.record(promptID)
        // Widgets can't change the library, so the app counts the copy when it next becomes active.
        WidgetUsageLog.shared?.record(promptID: promptID)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}
