//
//  MainWindowOpener.swift
//  PromptBuddy
//

#if os(macOS)
import SwiftUI

/// Opens the library window from places that have no SwiftUI environment, such as the app delegate.
/// The menu commands hand over SwiftUI's open-window action as soon as the app starts.
@MainActor
enum MainWindowOpener {
    private static var openWindow: OpenWindowAction?

    /// Keeps the action for later. Always returns `true`, so it can be called inside a commands builder.
    @discardableResult
    static func remember(_ action: OpenWindowAction) -> Bool {
        openWindow = action
        return true
    }

    static func open() {
        openWindow?(id: WindowID.main)
        NSApp.activate()
    }
}
#endif
