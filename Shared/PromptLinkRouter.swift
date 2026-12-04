//
//  PromptLinkRouter.swift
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

/// Hands requests from intents to the app's library. Shared code can't see the library, so each app registers its
/// handlers at launch. The widget extensions register none; the intents that use them only run in the app.
@MainActor
enum PromptLinkRouter {
    /// Opens a prompt, or opens it with its fill-in sheet.
    static var handler: ((PromptDeepLink) -> Void)?
    /// Starts a new, empty prompt in the editor.
    static var newPromptHandler: (() -> Void)?
}
