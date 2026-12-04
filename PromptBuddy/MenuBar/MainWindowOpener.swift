//
//  MainWindowOpener.swift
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

/// Opens the library window from places that have no SwiftUI environment, such as the app delegate.
/// The menu commands hand over SwiftUI's open-window action as soon as the app starts.
@MainActor
enum MainWindowOpener {
    private static var openWindow: OpenWindowAction?

    /// Keeps the action for later. Always returns `true`, so it can be called inside a commands builder.
    @discardableResult
    static func remember(_ action: OpenWindowAction) -> Bool {
        openWindow = action
        return true
    }

    static func open() {
        openWindow?(id: WindowID.main)
        NSApp.activate()
    }
}
#endif
