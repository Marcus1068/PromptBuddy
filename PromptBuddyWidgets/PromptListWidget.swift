//
//  PromptListWidget.swift
//  PromptBuddyWidgets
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
