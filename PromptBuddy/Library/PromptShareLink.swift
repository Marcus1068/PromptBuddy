//
//  PromptShareLink.swift
//  PromptBuddy
//

import SwiftUI

/// Opens the standard macOS share menu (Mail, Messages, AirDrop, Notes, …) for a prompt.
/// The prompt text is shared as plain text; the title becomes the subject where supported, for example in Mail.
///
/// Prompts with placeholders open the fill-in dialog first, so the shared text contains the values.
struct PromptShareLink: View {
    @Environment(LibraryModel.self) private var library
    let prompt: Prompt

    var body: some View {
        Group {
            if prompt.placeholders.isEmpty {
                ShareLink(
                    "Teilen …",
                    item: prompt.content,
                    subject: Text(prompt.displayTitle)
                )
            } else {
                Button("Teilen …", systemImage: "square.and.arrow.up") {
                    library.share(prompt)
                }
            }
        }
        .disabled(prompt.content.isEmpty)
        .help("Prompt per Mail, Nachrichten oder AirDrop teilen")
    }
}
