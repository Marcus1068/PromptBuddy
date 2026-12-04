//
//  PromptListConfigurationIntent.swift
//  PromptBuddyWidgets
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
