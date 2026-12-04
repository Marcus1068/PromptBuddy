//
//  PromptListConfigurationIntent.swift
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

/// The settings of the prompts widget: favorites, recently used prompts or the prompts with a tag.
struct PromptListConfigurationIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Prompts auswählen"
    static let description = IntentDescription("Wähle, welche Prompts das Widget zeigt.")

    @Parameter(title: "Quelle", default: .favorites)
    var source: WidgetPromptSource

    @Parameter(title: "Tag")
    var tag: WidgetTagEntity?

    static var parameterSummary: some ParameterSummary {
        When(\.$source, .equalTo, .tag) {
            Summary {
                \.$source
                \.$tag
            }
        } otherwise: {
            Summary {
                \.$source
            }
        }
    }
}
