//
//  CopyPromptControlConfigurationIntent.swift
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
import WidgetKit

/// The setting of the "Prompt kopieren" control: which prompt it copies.
struct CopyPromptControlConfigurationIntent: ControlConfigurationIntent {
    static let title: LocalizedStringResource = "Prompt auswählen"
    static let description = IntentDescription("Wähle den Prompt, den die Steuerung kopiert.")

    @Parameter(title: "Prompt")
    var prompt: WidgetPromptEntity?
}
