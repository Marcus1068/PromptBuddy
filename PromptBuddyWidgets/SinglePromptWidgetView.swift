//
//  SinglePromptWidgetView.swift
//  PromptBuddyWidgets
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
import WidgetKit

/// The single prompt widget: the whole widget copies the prompt, or opens the app to fill in its placeholders.
struct SinglePromptWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: SinglePromptEntry

    var body: some View {
        if let item = entry.item {
            PromptWidgetAction(item: item) {
                if isLockScreen {
                    SinglePromptLockScreenContent(item: item, isCopied: entry.isCopied)
                } else {
                    SinglePromptHomeContent(item: item, isCopied: entry.isCopied)
                }
            }
        } else {
            SinglePromptEmptyContent(isLockScreen: isLockScreen, isPromptDeleted: entry.isPromptDeleted)
        }
    }

    private var isLockScreen: Bool {
        #if os(iOS)
        family == .accessoryRectangular
        #else
        false
        #endif
    }
}

#Preview(as: .systemSmall) {
    SinglePromptWidget()
} timeline: {
    SinglePromptEntry.preview
    SinglePromptEntry(date: .now, item: SinglePromptEntry.preview.item, isCopied: true)
    SinglePromptEntry(date: .now, item: nil, isCopied: false, isPromptDeleted: true)
}
