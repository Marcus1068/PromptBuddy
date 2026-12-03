//
//  PlaceholderFillRequest.swift
//  PromptBuddy
//

import Foundation

/// Asks the UI to collect placeholder values before a prompt is copied.
struct PlaceholderFillRequest: Identifiable {
    let id = UUID()
    let prompt: Prompt
}
