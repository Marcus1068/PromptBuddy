//
//  LibraryModel+DeepLinks.swift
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

import Foundation

/// Opening `promptbuddy://` links, which widgets use for prompts with placeholders.
extension LibraryModel {
    /// Opens a link to a prompt. Other links are ignored.
    func handle(_ url: URL) {
        guard let link = PromptDeepLink(url: url) else { return }
        open(link)
    }

    /// Shows the prompt; a fill link also copies it, asking for placeholder values first.
    func open(_ link: PromptDeepLink) {
        guard let prompt = prompt(withUUID: link.promptID) else {
            alertMessage = String(localized: "Der Prompt wurde nicht gefunden.")
            return
        }
        reveal(prompt)
        if case .fill = link {
            copy(prompt)
        }
    }

    /// Starts a new, empty prompt under "Alle", not in whatever tag or sequence happens to be open.
    func startNewPrompt() {
        sidebarSelection = .all
        createPrompt()
    }
}
