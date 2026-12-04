//
//  PlaceholderFillRequest.swift
//  PromptBuddy
//

import Foundation

/// Asks the UI to collect placeholder values before a prompt is copied or shared.
struct PlaceholderFillRequest: Identifiable {
    let id = UUID()
    let prompt: Prompt
    let action: PlaceholderFillAction
}
