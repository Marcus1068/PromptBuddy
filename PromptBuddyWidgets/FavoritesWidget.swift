//
//  FavoritesWidget.swift
//  PromptBuddyWidgets
//

import SwiftUI
import WidgetKit

/// Favorite and recently used prompts; a tap copies one.
struct FavoritesWidget: Widget {
    static let kind = "FavoritesWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: Self.kind, provider: FavoritesProvider()) { entry in
            FavoritesWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Favoriten")
        .description("Kopiere deine Lieblings-Prompts mit einem Tipp.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
