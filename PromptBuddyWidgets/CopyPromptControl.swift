//
//  CopyPromptControl.swift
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

/// Copies a chosen prompt from Control Center, the Lock Screen, the Action button or the Mac menu bar.
/// A prompt with placeholders opens the app with its fill-in sheet instead.
struct CopyPromptControl: ControlWidget {
    static let kind = "CopyPromptControl"

    var body: some ControlWidgetConfiguration {
        AppIntentControlConfiguration(kind: Self.kind, provider: CopyPromptControlValueProvider()) { value in
            ControlWidgetButton(action: CopyPromptIntent(promptID: value.promptID)) {
                CopyPromptControlLabel(value: value)
            } actionLabel: { isActive in
                if isActive {
                    CopyPromptControlActionLabel(value: value)
                }
            }
        }
        .displayName("Prompt kopieren")
        .description("Kopiert einen gewählten Prompt in die Zwischenablage.")
        .promptsForUserConfiguration()
    }
}
