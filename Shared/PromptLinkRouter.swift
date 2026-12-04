//
//  PromptLinkRouter.swift
//  PromptBuddy
//

import Foundation

/// Hands prompt links from intents to the app's library. Shared code can't see the library, so each app
/// registers its handler at launch. The widget extensions register none; the intents that use it only run in the app.
@MainActor
enum PromptLinkRouter {
    static var handler: ((PromptDeepLink) -> Void)?
}
