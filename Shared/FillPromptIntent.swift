//
//  FillPromptIntent.swift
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

/// Opens the app with the fill-in sheet for a prompt with placeholders. Widget buttons use it, because a widget
/// can't ask for placeholder values itself. It always runs in the app, which brings itself forward for it.
struct FillPromptIntent: AppIntent {
    static let title: LocalizedStringResource = "Prompt ausfüllen"
    /// Only for widget buttons. Shortcuts use "Prompt kopieren", which asks for placeholders too.
    static let isDiscoverable = false
    static let supportedModes: IntentModes = .foreground

    @Parameter(title: "Prompt-ID")
    var promptID: String

    init() {}

    init(promptID: String) {
        self.promptID = promptID
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        if let id = UUID(uuidString: promptID) {
            PromptLinkRouter.handler?(.fill(id))
        }
        return .result()
    }
}
