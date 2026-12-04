//
//  LibraryModel+DeepLinks.swift
//  PromptBuddy
//

import Foundation

/// Opening `promptbuddy://` links, which widgets use for prompts with placeholders.
extension LibraryModel {
    /// Opens a link to a prompt. Other links are ignored.
    func handle(_ url: URL) {
        guard let link = PromptDeepLink(url: url) else { return }
        open(link)
    }

    /// Shows the prompt; a fill link also copies it, asking for placeholder values first.
    func open(_ link: PromptDeepLink) {
        guard let prompt = prompt(withUUID: link.promptID) else {
            alertMessage = String(localized: "Der Prompt wurde nicht gefunden.")
            return
        }
        reveal(prompt)
        if case .fill = link {
            copy(prompt)
        }
    }

    /// Starts a new, empty prompt under "Alle", not in whatever tag or sequence happens to be open.
    func startNewPrompt() {
        sidebarSelection = .all
        createPrompt()
    }
}
