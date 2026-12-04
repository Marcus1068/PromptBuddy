//
//  DockPresenceModifier.swift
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

#if os(macOS)
import SwiftUI

/// Tells the menu bar settings when a window opens and closes, so a menu bar app shows its Dock icon and menus
/// only while one of its windows is open.
struct DockPresenceModifier: ViewModifier {
    let settings: MenuBarSettings

    func body(content: Content) -> some View {
        content
            .onAppear { settings.windowDidOpen() }
            .onDisappear { settings.windowDidClose() }
    }
}

extension View {
    /// Shows the Dock icon while this window is open, even when it's turned off in the settings.
    func showsDockIconWhileOpen(_ settings: MenuBarSettings) -> some View {
        modifier(DockPresenceModifier(settings: settings))
    }
}
#endif
