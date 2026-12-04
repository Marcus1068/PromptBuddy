//
//  PromptWidgetAction.swift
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

import AppIntents
import SwiftUI
import WidgetKit

/// What a tap on a prompt in a widget does: copy it right away, or open the app to fill in its placeholders,
/// which a widget can't ask for. Both are buttons, because small widgets don't support links.
struct PromptWidgetAction<Label: View>: View {
    let item: WidgetPromptItem
    @ViewBuilder let label: Label

    var body: some View {
        if item.hasPlaceholders {
            Button(intent: FillPromptIntent(promptID: item.id)) {
                label
            }
            .buttonStyle(.plain)
        } else {
            Button(intent: CopyPromptIntent(promptID: item.id)) {
                label
            }
            .buttonStyle(.plain)
        }
    }
}
