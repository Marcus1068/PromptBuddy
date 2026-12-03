//
//  Clipboard.swift
//  PromptBuddy
//

import AppKit

/// Access to the general pasteboard. SwiftUI has no API to write to it on macOS.
enum Clipboard {
    static func copy(_ string: String) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(string, forType: .string)
    }

    static func string() -> String? {
        NSPasteboard.general.string(forType: .string)
    }
}
