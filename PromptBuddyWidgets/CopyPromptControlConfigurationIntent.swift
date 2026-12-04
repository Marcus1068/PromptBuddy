//
//  CopyPromptControlConfigurationIntent.swift
//  PromptBuddyWidgets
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
