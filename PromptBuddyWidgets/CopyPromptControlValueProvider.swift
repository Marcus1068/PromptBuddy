//
//  CopyPromptControlValueProvider.swift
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

/// Reads the chosen prompt from the widget snapshot for the "Prompt kopieren" control.
struct CopyPromptControlValueProvider: AppIntentControlValueProvider {
    func previewValue(configuration: CopyPromptControlConfigurationIntent) -> CopyPromptControlValue {
        CopyPromptControlValue.resolve(configuration.prompt, in: nil)
    }

    func currentValue(configuration: CopyPromptControlConfigurationIntent) async throws -> CopyPromptControlValue {
        CopyPromptControlValue.resolve(configuration.prompt, in: WidgetSnapshot.load()?.items)
    }
}
