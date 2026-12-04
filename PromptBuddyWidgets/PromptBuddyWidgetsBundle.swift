//
//  PromptBuddyWidgetsBundle.swift
//  PromptBuddyWidgets
//

import SwiftUI
import WidgetKit

/// The widgets of PromptBuddy on Mac, iPad and iPhone.
@main
struct PromptBuddyWidgetsBundle: WidgetBundle {
    var body: some Widget {
        PromptListWidget()
        SinglePromptWidget()
    }
}
