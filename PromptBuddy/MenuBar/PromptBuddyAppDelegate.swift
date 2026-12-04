//
//  PromptBuddyAppDelegate.swift
//  PromptBuddy
//

#if os(macOS)
import AppKit

/// Starts the app as a menu bar app when the Dock icon is turned off, and opens the library window when the app
/// is opened again from Finder or Spotlight while it runs without a window.
@MainActor
final class PromptBuddyAppDelegate: NSObject, NSApplicationDelegate {
    func applicationWillFinishLaunching(_ notification: Notification) {
        if !MenuBarSettings.showsDockIcon(in: .standard) {
            NSApp.setActivationPolicy(.accessory)
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        guard !hasVisibleWindows else { return true }
        MainWindowOpener.open()
        return false
    }
}
#endif
