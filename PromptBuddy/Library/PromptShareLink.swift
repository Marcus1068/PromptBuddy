//
//  PromptShareLink.swift
//  PromptBuddy
//

import SwiftUI

/// Opens the standard macOS share menu (Mail, Messages, AirDrop, Notes, …) for a prompt.
/// The prompt text is shared as plain text; the title becomes the subject where supported, for example in Mail.
struct PromptShareLink: View {
    let prompt: Prompt

    var body: some View {
        ShareLink(
            "Teilen …",
            item: prompt.content,
            subject: Text(prompt.displayTitle)
        )
        .disabled(prompt.content.isEmpty)
        .help("Prompt per Mail, Nachrichten oder AirDrop teilen")
    }
}
