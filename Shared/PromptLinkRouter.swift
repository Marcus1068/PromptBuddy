//
//  PromptLinkRouter.swift
//  PromptBuddy
//

import Foundation

/// Hands requests from intents to the app's library. Shared code can't see the library, so each app registers its
/// handlers at launch. The widget extensions register none; the intents that use them only run in the app.
@MainActor
enum PromptLinkRouter {
    /// Opens a prompt, or opens it with its fill-in sheet.
    static var handler: ((PromptDeepLink) -> Void)?
    /// Starts a new, empty prompt in the editor.
    static var newPromptHandler: (() -> Void)?
}
