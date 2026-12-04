//
//  CopyPromptControlValueProvider.swift
//  PromptBuddyWidgets
//

import AppIntents
import WidgetKit

/// Reads the chosen prompt from the widget snapshot for the "Prompt kopieren" control.
struct CopyPromptControlValueProvider: AppIntentControlValueProvider {
    func previewValue(configuration: CopyPromptControlConfigurationIntent) -> CopyPromptControlValue {
        CopyPromptControlValue.resolve(configuration.prompt, in: [])
    }

    func currentValue(configuration: CopyPromptControlConfigurationIntent) async throws -> CopyPromptControlValue {
        CopyPromptControlValue.resolve(configuration.prompt, in: WidgetSnapshot.load()?.items ?? [])
    }
}
