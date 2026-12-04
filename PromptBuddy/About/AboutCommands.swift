//
//  AboutCommands.swift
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

/// Replaces the standard About panel with PromptBuddy's own About window.
/// Also hands the open-window action to `MainWindowOpener`, since commands exist from launch on.
struct AboutCommands: Commands {
    @Environment(\.openWindow) private var openWindow

    var body: some Commands {
        // A commands builder only accepts declarations here, so the result is bound to `_`.
        // swiftlint:disable:next redundant_discardable_let
        let _ = MainWindowOpener.remember(openWindow)

        CommandGroup(replacing: .appInfo) {
            Button("Über PromptBuddy") {
                openWindow(id: WindowID.about)
            }
        }
    }
}
