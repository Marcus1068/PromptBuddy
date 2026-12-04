//
//  PromptBuddyShortcuts.swift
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

/// The shortcuts that are ready without setup, for Siri, Spotlight and the Action button.
/// The phrases are a contract with users once shipped: add new ones, don't rename or remove them.
struct PromptBuddyShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: CopyPromptToClipboardIntent(),
            phrases: [
                "Kopiere \(\.$prompt) mit \(.applicationName)",
                "Prompt mit \(.applicationName) kopieren",
                "Prompt aus \(.applicationName) kopieren"
            ],
            shortTitle: "Prompt kopieren",
            systemImageName: "doc.on.doc"
        )
        AppShortcut(
            intent: OpenPromptIntent(),
            phrases: [
                "Öffne \(\.$target) in \(.applicationName)",
                "Prompt in \(.applicationName) öffnen"
            ],
            shortTitle: "Prompt öffnen",
            systemImageName: "text.bubble"
        )
        AppShortcut(
            intent: CreatePromptIntent(),
            phrases: [
                "Neuer Prompt in \(.applicationName)",
                "Prompt in \(.applicationName) anlegen"
            ],
            shortTitle: "Neuer Prompt",
            systemImageName: "square.and.pencil"
        )
    }
}
