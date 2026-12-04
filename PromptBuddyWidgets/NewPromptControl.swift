//
//  NewPromptControl.swift
//  PromptBuddyWidgets
//

import SwiftUI
import WidgetKit

/// Opens the app with a new, empty prompt in the editor.
struct NewPromptControl: ControlWidget {
    static let kind = "NewPromptControl"

    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: Self.kind) {
            ControlWidgetButton(action: NewPromptIntent()) {
                Label("Neuer Prompt", systemImage: "square.and.pencil")
            }
        }
        .displayName("Neuer Prompt")
        .description("Öffnet PromptBuddy mit einem neuen Prompt.")
    }
}
