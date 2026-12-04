//
//  PromptBuddyWidgetsBundle.swift
//  PromptBuddyWidgets
//

import SwiftUI
import WidgetKit

/// The widgets and controls of PromptBuddy on Mac, iPad and iPhone.
@main
struct PromptBuddyWidgetsBundle: WidgetBundle {
    var body: some Widget {
        PromptListWidget()
        SinglePromptWidget()
        CopyPromptControl()
        NewPromptControl()
    }
}
