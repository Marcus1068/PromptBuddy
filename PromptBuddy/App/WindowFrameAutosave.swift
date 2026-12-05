//
//  WindowFrameAutosave.swift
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

import AppKit
import SwiftUI

/// Saves the position and size of the hosting window and restores them on the next launch.
///
/// SwiftUI only restores window frames when macOS state restoration is active, which depends on
/// "Close windows when quitting an application" in System Settings. AppKit's frame autosave works
/// regardless and also keeps the frame when the window is closed and reopened.
struct WindowFrameAutosave: NSViewRepresentable {
    let name: String

    func makeNSView(context: Context) -> AutosaveView {
        AutosaveView(name: name)
    }

    func updateNSView(_ nsView: AutosaveView, context: Context) {}

    final class AutosaveView: NSView {
        private let name: String

        init(name: String) {
            self.name = name
            super.init(frame: .zero)
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) {
            fatalError("init(coder:) is not supported")
        }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            guard let window, window.frameAutosaveName != name else { return }
            if ScreenshotMode.isActive {
                // A fixed size for App Store screenshots, without touching the remembered frame.
                window.setContentSize(ScreenshotMode.windowSize)
                window.center()
                return
            }
            // Restore first: setting the autosave name would otherwise save the default frame.
            window.setFrameUsingName(name)
            window.setFrameAutosaveName(name)
        }
    }
}

extension View {
    /// Remembers the window's position and size under `name`.
    func windowFrameAutosave(_ name: String) -> some View {
        background {
            WindowFrameAutosave(name: name)
                .frame(width: 0, height: 0)
                .accessibilityHidden(true)
        }
    }
}
