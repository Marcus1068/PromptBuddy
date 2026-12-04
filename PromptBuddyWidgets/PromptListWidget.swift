//
//  PromptListWidget.swift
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

/// Favorite, recently used or tagged prompts; a tap copies one.
struct PromptListWidget: Widget {
    /// Kept from the first version, so widgets already placed keep working.
    static let kind = "FavoritesWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: Self.kind,
            intent: PromptListConfigurationIntent.self,
            provider: PromptListProvider()
        ) { entry in
            PromptListWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Prompts")
        .description("Kopiere Favoriten, zuletzt verwendete Prompts oder die eines Tags mit einem Tipp.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
