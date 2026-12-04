//
//  CopyPromptControl.swift
//  PromptBuddyWidgets
//

import SwiftUI
import WidgetKit

/// Copies a chosen prompt from Control Center, the Lock Screen, the Action button or the Mac menu bar.
/// A prompt with placeholders opens the app with its fill-in sheet instead.
struct CopyPromptControl: ControlWidget {
    static let kind = "CopyPromptControl"

    var body: some ControlWidgetConfiguration {
        AppIntentControlConfiguration(kind: Self.kind, provider: CopyPromptControlValueProvider()) { value in
            ControlWidgetButton(action: CopyPromptIntent(promptID: value.promptID)) {
                CopyPromptControlLabel(value: value)
            } actionLabel: { isActive in
                if isActive {
                    CopyPromptControlActionLabel(hasPlaceholders: value.hasPlaceholders)
                }
            }
        }
        .displayName("Prompt kopieren")
        .description("Kopiert einen gewählten Prompt in die Zwischenablage.")
        .promptsForUserConfiguration()
    }
}
