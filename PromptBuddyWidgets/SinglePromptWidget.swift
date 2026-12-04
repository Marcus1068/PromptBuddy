//
//  SinglePromptWidget.swift
//  PromptBuddyWidgets
//

import SwiftUI
import WidgetKit

/// One chosen prompt as a large copy button, also on the Lock Screen of iPhone and iPad.
struct SinglePromptWidget: Widget {
    static let kind = "SinglePromptWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: Self.kind,
            intent: SinglePromptConfigurationIntent.self,
            provider: SinglePromptProvider()
        ) { entry in
            SinglePromptWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Ein Prompt")
        .description("Kopiere einen bestimmten Prompt mit einem Tipp.")
        .supportedFamilies(Self.families)
    }

    private static var families: [WidgetFamily] {
        #if os(iOS)
        [.systemSmall, .accessoryRectangular]
        #else
        [.systemSmall]
        #endif
    }
}
