//
//  SinglePromptConfigurationIntent.swift
//  PromptBuddyWidgets
//

import AppIntents
import WidgetKit

/// The setting of the single prompt widget: which prompt it copies.
struct SinglePromptConfigurationIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Prompt auswählen"
    static let description = IntentDescription("Wähle den Prompt, den das Widget kopiert.")

    @Parameter(title: "Prompt")
    var prompt: WidgetPromptEntity?
}
