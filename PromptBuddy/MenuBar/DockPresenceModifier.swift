//
//  DockPresenceModifier.swift
//  PromptBuddy
//

#if os(macOS)
import SwiftUI

/// Tells the menu bar settings when a window opens and closes, so a menu bar app shows its Dock icon and menus
/// only while one of its windows is open.
struct DockPresenceModifier: ViewModifier {
    let settings: MenuBarSettings

    func body(content: Content) -> some View {
        content
            .onAppear { settings.windowDidOpen() }
            .onDisappear { settings.windowDidClose() }
    }
}

extension View {
    /// Shows the Dock icon while this window is open, even when it's turned off in the settings.
    func showsDockIconWhileOpen(_ settings: MenuBarSettings) -> some View {
        modifier(DockPresenceModifier(settings: settings))
    }
}
#endif
